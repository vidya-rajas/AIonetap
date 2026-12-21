$assets = @'
@@ASSETS@@
'@ -split '\r?\n'
$storeRoot = Join-Path $env:LOCALAPPDATA 'startAIonetap\tools'
$cpu = if ($env:PROCESSOR_ARCHITEW6432) { $env:PROCESSOR_ARCHITEW6432 } else { $env:PROCESSOR_ARCHITECTURE }
$platform = switch ($cpu) { 'AMD64' {'win-x64'} 'ARM64' {'win-arm64'} default {'unsupported'} }

function Get-ArchiveDigest([string]$Path, [string]$Algorithm) {
    $hasher = if ($Algorithm -eq 'SHA512') { [Security.Cryptography.SHA512]::Create() } else { [Security.Cryptography.SHA256]::Create() }
    $stream = [IO.File]::OpenRead($Path)
    try { return [BitConverter]::ToString($hasher.ComputeHash($stream)).Replace('-','') }
    finally { $stream.Dispose(); $hasher.Dispose() }
}

function Get-Bundle([string]$Tool) {
    if ($Tool -eq 'switch' -and $platform -eq 'win-arm64') { throw '此 CLI 未提供原生 Windows ARM64 包。' }
    $row = $assets | Where-Object { $_.StartsWith("$Tool|$platform|") -or $_.StartsWith("$Tool|all|") } | Select-Object -First 1
    if (!$row) { throw "没有适用于 $platform 的 $Tool 安装包。" }
    $id,$os,$version,$size,$url,$hash,$alt,$previous = $row -split '\|'
    $file = switch ($Tool) {
        'dsh' { 'deepseek-harness-sdk-runtime-win-x64.exe' }
        'switch' { 'cc-switch.exe' }
        'scoopcore' { 'scoop.ps1' }
        'qwen' { 'model.gguf' }
        'llama' { 'llama-cli.exe' }
        default { "$Tool.exe" }
    }
    return @{ Id=$id; Version=$version; Size=[int]$size; Url=$url; Hash=$hash; Alt=$alt; Previous=$previous
              Dir=(Join-Path $storeRoot "$id-$version-$os"); File=$file; Archive=($url.Split('/')[-1]) }
}

function Find-Installed($Bundle) {
    $marker = Join-Path $Bundle.Dir '.startai'
    if (Test-Path -LiteralPath $marker -PathType Leaf) {
        $parts = [IO.File]::ReadAllLines($marker)
        if ($parts.Length -ne 2 -or ($parts[0] -ne $Bundle.Hash -and (!$Bundle.Previous -or $parts[0] -ne $Bundle.Previous))) { return }
        $file = [IO.Path]::GetFullPath((Join-Path $Bundle.Dir $parts[1]))
        if ($file.StartsWith($Bundle.Dir+'\',[StringComparison]::OrdinalIgnoreCase) -and
            [IO.Path]::GetFileName($file) -eq $Bundle.File -and [IO.File]::Exists($file)) { return $file }
    }
}

# The mirror prefix can point at a Gitee release directory or an HTTPS file server.
function Test-PackageUrl([string]$Url) {
    if ($Url -cnotmatch '^https://([A-Za-z0-9.-]+\.[A-Za-z]{2,})(?:/[^\s\\"]*)?$') { return $false }
    $domain = $Matches[1]
    return ($domain -notmatch '(^|\.)(github\.com|githubusercontent\.com|githubassets\.com|github\.io|githubapp\.com)$')
}

function Get-Sources($Bundle) {
    $base = $env:STARTAI_MIRROR
    if (!$base) { $base = '@@MIRROR@@' }
    if ($base) {
        if (!(Test-PackageUrl $base) -or $base -cnotmatch '^https://[a-zA-Z0-9.-]+(?:/[-a-zA-Z0-9._~]+)*/?$' -or $base.Contains('..')) {
            throw '下载源无效，请使用无参数的 HTTPS 目录地址。'
        }
        $base.TrimEnd('/') + '/' + $Bundle.Archive
    }
    if ($env:STARTAI_MIRROR_ONLY -eq '1') { return }
    $sources = @($Bundle.Alt -split ',')
    if ($Bundle.Id -eq 'qwen' -and $env:STARTAI_MODEL_MIRROR -eq '1') {
        $sources = @($sources | Where-Object { $_ -like 'https://hf-mirror.com/*' }) + @($sources | Where-Object { $_ -notlike 'https://hf-mirror.com/*' })
    }
    $sources
}

function Get-SourceLabel($Bundle) {
    if ($env:STARTAI_CACHE -and (Test-Path -LiteralPath (Join-Path $env:STARTAI_CACHE $Bundle.Archive) -PathType Leaf)) { return '本地缓存' }
    if ($env:STARTAI_OFFLINE -eq '1') { return '离线缓存缺失' }
    $hosts = @(Get-Sources $Bundle | ForEach-Object { ([uri]$_).Host })
    if (!$hosts.Count) { return '未设置专用镜像' }
    return ($hosts -join ' → ')
}

function Save-FromSource([string]$Url, [string]$Dest) {
    # Never auto-follow redirects. Check every target before connecting.
    $curl = Join-Path $env:SystemRoot 'System32\curl.exe'
    for ($hop=0; $hop -lt 7; $hop++) {
        if (!(Test-PackageUrl $Url)) { throw '不允许的跳转' }
        if (Test-Path -LiteralPath $curl -PathType Leaf) {
            $result = & $curl -q -fS --progress-bar --proto '=https' --connect-timeout 12 --max-time 1200 --speed-limit 2048 --speed-time 60 -A 'startAIonetap/2.6' -w '%{http_code} %{redirect_url}' -o $Dest $Url
            if ($LASTEXITCODE -ne 0) { throw '网络请求失败' }
            if ($result -match '^200(?: |$)') { return }
            if ($result -notmatch '^30[12378] (https://.+)$') { throw '镜像响应无效' }
            $Url = $Matches[1]
        } else {
            $req = [Net.HttpWebRequest]::Create($Url)
            $req.AllowAutoRedirect = $false
            $req.Timeout = 20000
            $req.ReadWriteTimeout = 40000
            $req.UserAgent = 'startAIonetap/2.6'
            $response = $req.GetResponse()
            try {
                if ([int]$response.StatusCode -eq 200) {
                    $out = [IO.File]::Create($Dest)
                    try { $response.GetResponseStream().CopyTo($out) } finally { $out.Dispose() }
                    return
                }
                $next = $response.Headers['Location']
                if (!$next -or [int]$response.StatusCode -notin 301,302,303,307,308) { throw '镜像响应无效' }
                $Url = [uri]::new([uri]$Url,$next).AbsoluteUri
            } finally { $response.Dispose() }
        }
    }
    throw '跳转过多'
}

function Receive-Archive($Bundle, [string]$Dest) {
    $algorithm = if ($Bundle.Hash.Length -eq 128) { 'SHA512' } else { 'SHA256' }
    if ($env:STARTAI_CACHE) {
        $cached = Join-Path $env:STARTAI_CACHE $Bundle.Archive
        if (Test-Path -LiteralPath $cached -PathType Leaf) {
            Write-Host "  使用离线文件  $($Bundle.Archive)"
            Copy-Item -LiteralPath $cached -Destination $Dest
            if ((Get-ArchiveDigest $Dest $algorithm) -ne $Bundle.Hash) { throw "离线文件校验失败，已停止。请重新获取 $($Bundle.Archive) 并替换缓存中的损坏文件。" }
            return
        }
    }
    if ($env:STARTAI_OFFLINE -eq '1') { throw "离线目录缺少 $($Bundle.Archive)" }
    foreach ($url in @(Get-Sources $Bundle)) {
        Write-Host "  正在下载  $(([uri]$url).Host)  $($Bundle.Archive)"
        try {
            Save-FromSource $url $Dest
            if ((Get-ArchiveDigest $Dest $algorithm) -eq $Bundle.Hash) { return }
            Write-Host '文件校验失败，已拒绝该副本。' -ForegroundColor Yellow
        } catch { Write-Host '镜像请求失败或跳转不受支持。' -ForegroundColor Yellow }
    }
    throw "无可用镜像。可将 $($Bundle.Archive) 放入启动器旁的 cache 目录，或设置 STARTAI_CACHE。"
}

function Install-Bundle($Bundle) {
    $null = New-Item -ItemType Directory -Force -Path $storeRoot
    if (Test-Path -LiteralPath $Bundle.Dir) { throw "保留已存在的目录，请先检查 $($Bundle.Dir)" }
    $tmp = Join-Path $storeRoot ([guid]::NewGuid().ToString('N'))
    $null = New-Item -ItemType Directory -Path $tmp
    try {
        $archive = Join-Path $tmp $Bundle.Archive
        Receive-Archive $Bundle $archive
        $dir = Join-Path $tmp 'payload'
        $null = New-Item -ItemType Directory -Path $dir
        if ($Bundle.Id -in 'qwen','omp') {
            Move-Item -LiteralPath $archive -Destination (Join-Path $dir $Bundle.File)
        } else {
            $tar = Find-Program 'tar'
            if (!$tar) { throw '需要 Windows 自带的 tar.exe。' }
            & $tar -xf $archive -C $dir
            if ($LASTEXITCODE -ne 0) { throw '解包失败，请检查剩余磁盘空间。' }
        }
        $candidate = Get-ChildItem -LiteralPath $dir -File -Recurse -Filter $Bundle.File | Select-Object -First 1
        if (!$candidate) { throw '安装包目录与预期不符。' }
        $relative = $candidate.FullName.Substring($dir.Length+1)
        [IO.File]::WriteAllLines((Join-Path $dir '.startai'),[string[]]@($Bundle.Hash,$relative))
        [IO.Directory]::Move($dir,$Bundle.Dir)
        Write-Host "  已校验并安装  $($Bundle.Id)  $($Bundle.Version)" -ForegroundColor Green
    } finally {
        if (Test-Path -LiteralPath $tmp) { Remove-Item -LiteralPath $tmp -Recurse -Force }
    }
}

function Find-ManagedTool($Bundle) {
    if ($scoopTools -and $scoopTools.Contains($Bundle.Id)) {
        $file = Find-Installed (Get-ScoopBundle $Bundle)
        if ($file) { return $file }
    }
    Find-Installed $Bundle
}

function Resolve-Tools([string[]]$Names) {
    $paths = @{}
    $needed = @()
    $mb = 0
    $network = 0
    $absent = @()
    foreach ($name in $Names) {
        $b = Get-Bundle $name
        $file = Find-ManagedTool $b
        if (!$file -and $name -in @('codex','claude','node','pi','omp','dsh')) {
            $file = Find-Program $name
            if ($file -and $name -eq 'node' -and !$preview) {
                $ver = & $file -v 2>$null
                if ("$ver" -notmatch '^v(2[0-9]|[3-9][0-9])\.') { $file = $null }
            }
        }
        if ($file) {
            Write-Host "  复用  $name  $file"
            $paths[$name] = $file
        } else {
            $needed += $b
            $mb += $b.Size
            if (!$env:STARTAI_CACHE -or ![IO.File]::Exists((Join-Path $env:STARTAI_CACHE $b.Archive))) {
                $network += $b.Size
                $absent += $b.Archive
            }
            Write-Host "  准备  $name  $($b.Version)  约 $($b.Size) MB  $(Get-SourceLabel $b)"
        }
    }
    if ($needed.Count) {
        Write-Host "  安装包约 $mb MB  ·  还需下载约 $network MB  ·  $storeRoot"
        if ($preview) { return }
        if ($env:STARTAI_OFFLINE -eq '1' -and $absent.Count) {
            throw "离线目录缺少 $($absent -join '、')。请完整解压离线包，再重试。"
        }
        if (@($needed | Where-Object { $_.Id -notin 'qwen','omp' }).Count -and !(Find-Program 'tar')) {
            throw '缺少解压工具 tar.exe，请检查 Windows 系统工具后重试。'
        }
        $free = [IO.DriveInfo]::new([IO.Path]::GetPathRoot($storeRoot)).AvailableFreeSpace
        if ($free -lt (($mb * 3 + 100) * 1MB)) { throw '空间不足，请预留约三倍下载体积用于解包。' }
        if ((Read-Choice '仅安装以上缺少的组件？[y/N]') -ne 'y') { return }
        foreach ($b in $needed) {
            Install-Bundle $b
            $paths[$b.Id] = Find-Installed $b
            if (!$paths[$b.Id]) { throw '未找到安装结果。' }
        }
    }
    if (!$preview) { return $paths }
}
