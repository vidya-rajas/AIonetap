# For the user's existing Git-backed Scoop installation only.
function Test-ScoopRemote([string]$Url) {
    if ($env:STARTAI_OFFLINE -eq '1') { throw '离线模式不能验证新镜像，仍可恢复备份。' }
    $req = [Net.HttpWebRequest]::Create("$Url/info/refs?service=git-upload-pack")
    $req.AllowAutoRedirect = $false
    $req.Timeout = 15000
    $req.ReadWriteTimeout = 15000
    $response = $req.GetResponse()
    try {
        if ([int]$response.StatusCode -ne 200) { throw 'Git 服务未响应。' }
        $reader = [IO.StreamReader]::new($response.GetResponseStream())
        try {
            if ($reader.ReadLine() -notmatch '^[0-9a-f]{4}# service=git-upload-pack$') { throw '无效的 Git 服务。' }
        } finally { $reader.Dispose() }
    } finally { $response.Dispose() }
}

function Get-ScoopRemote([string]$Key) {
    if ($Key -eq 'scoop') {
        $value = & $scoopPS -NoProfile -File $entry config SCOOP_REPO
        if ($LASTEXITCODE) { throw '读取 Scoop 配置失败。' }
        if ("$value" -match 'is not set$') { return 'unset' }
    } else {
        $bucket = Join-Path $scoopBase "buckets\$Key"
        if (!(Test-Path -LiteralPath (Join-Path $bucket '.git') -PathType Container)) { return }
        $value = & $git -C $bucket config --local --get-all remote.origin.url
        if ($LASTEXITCODE -or @($value).Count -ne 1) { throw "请检查 $Key 的 origin 配置。" }
    }
    return ("$value").Trim()
}

function Set-ScoopRemote([string]$Key,[string]$Url) {
    if ($Key -eq 'scoop') {
        if ($Url -eq 'unset') { & $scoopPS -NoProfile -File $entry config rm SCOOP_REPO | Out-Null }
        else { & $scoopPS -NoProfile -File $entry config SCOOP_REPO $Url | Out-Null }
    } else {
        $bucket = Join-Path $scoopBase "buckets\$Key"
        & $git -C $bucket config --local remote.origin.url $Url
    }
    if ($LASTEXITCODE -or (Get-ScoopRemote $Key) -cne $Url) { throw "无法写入或验证 $Key。" }
}

function Invoke-ScoopMirror([string]$Shim) {
    $scoopBase = Split-Path (Split-Path $Shim)
    $entry = Join-Path $scoopBase 'apps\scoop\current\bin\scoop.ps1'
    $scoopPS = Join-Path $PSHOME 'powershell.exe'
    if (!(Test-Path -LiteralPath $scoopPS)) { $scoopPS = Join-Path $PSHOME 'pwsh.exe' }
    if (!(Test-Path -LiteralPath $entry -PathType Leaf) -or
        ($env:SCOOP -and [IO.Path]::GetFullPath($env:SCOOP).TrimEnd('\') -ne $scoopBase)) {
        throw '未能确认系统 Scoop 的根目录，已保留现有配置。'
    }
    $git = Find-Program git
    if (!$git) { throw '需要 Git 才能管理 Scoop 仓库。' }
    $keys = [ordered]@{scoop='scoop';main='main';extras='extras';versions='versions';java='java';nonportable='nonportable';'nerd-fonts'='scoop-nerd-fonts';nirsoft='nirsoft';php='php';sysinternals='scoop-sysinternals';games='scoop-games'}
    $baseUrl = (($catalog | Where-Object { $_.StartsWith('scoop|') } | Select-Object -First 1) -split '\|')[2]
    if ($baseUrl -ne 'https://mirror.nju.edu.cn/git/scoop/') { throw '缺少受支持的 Scoop 镜像。' }
    $action = $env:STARTAI_SOURCE
    Write-Host "  系统 Scoop  $scoopBase"
    Write-Host '  仅更改核心更新地址及已安装的官方 bucket。不会下载更新、删除仓库或改变软件安装包地址。'
    if (!$action) {
        $index = Select-MenuItem @('南京大学 · MirrorZ','恢复原始更新地址') '选择操作'
        if ($index -lt 0) { return }
        $action = @($baseUrl,'restore')[$index]
    }
    $restore = $action -eq 'restore'
    if (!$restore -and $action -ne $baseUrl) { throw '未知镜像。' }
    $backup = Join-Path $env:LOCALAPPDATA 'startAIonetap\scoop-remotes.json'
    $originals = @{}
    if (Test-Path -LiteralPath $backup) {
        $data = [IO.File]::ReadAllText($backup) | ConvertFrom-Json
        if ($data.root -ne $scoopBase) { throw '备份属于另一个 Scoop 目录。' }
        foreach ($p in $data.urls.psobject.Properties) {
            if (!$keys.Contains($p.Name)) { throw '无法识别备份。' }
            $originals[$p.Name] = $p.Value
        }
    } elseif ($restore) { throw '尚无 Scoop 镜像备份。' }
    $steps = @()
    foreach ($key in $keys.Keys) {
        if ($restore -and !$originals.ContainsKey($key)) { continue }
        $old = Get-ScoopRemote $key
        $new = $baseUrl + $keys[$key] + '.git'
        $repo = switch ($key) {
            'nerd-fonts' {'matthewjberger/scoop-nerd-fonts'}
            default { "ScoopInstaller/$key" }
        }
        $pattern = '^https://github\.com/' + [regex]::Escape($repo) + '(\.git)?/?$'
        if ($restore) {
            $target = $originals[$key]
            if ($target -notmatch $pattern -and !($key -eq 'scoop' -and $target -eq 'unset')) { throw '备份不符合预期。' }
            if ($old -eq $target) { continue }
            if ($old -ne $new) { throw "$key 已被外部修改或移除。未覆盖，保留备份。" }
        } else {
            if (!$old -or $old -eq $new) { continue }
            if ($old -notmatch $pattern -and !($key -eq 'scoop' -and $old -eq 'unset')) {
                Write-Host "  跳过自定义来源  $key"
                continue
            }
            if (!$originals.ContainsKey($key)) { $originals[$key] = $old }
            $target = $new
        }
        $steps += @{Key=$key;Before=$old;After=$target}
        Write-Host "  $key  $old  →  $target"
    }
    if (!$steps.Count) {
        Write-Host '无需更改。'
        if ($restore -and !$preview -and (Read-Choice '所有地址都已恢复。清除旧备份？[y/N]') -eq 'y') {
            Remove-Item -LiteralPath $backup
        }
        return
    }
    if ($preview -or (Read-Choice '永久写入上述更新地址？[y/N]') -ne 'y') { return }
    if (!$restore) {
        foreach ($step in $steps) {
            Write-Host "  正在验证  $($step.Key)"
            Test-ScoopRemote $step.After
        }
        $null = New-Item -ItemType Directory -Force -Path (Split-Path $backup)
        $json = @{root=$scoopBase;urls=$originals} | ConvertTo-Json
        [IO.File]::WriteAllText($backup,$json)
    }
    $undo = @()
    try {
        foreach ($step in $steps) {
            if ((Get-ScoopRemote $step.Key) -ne $step.Before) { throw '配置已变化。' }
            $undo = @($step) + $undo
            Set-ScoopRemote $step.Key $step.After
        }
    } catch {
        foreach ($step in $undo) {
            try { Set-ScoopRemote $step.Key $step.Before } catch { Write-Warning "回滚失败  $($step.Key)" }
        }
        throw "写入失败，已尝试回滚。请核对备份  $backup"
    }
    if ($restore) { Remove-Item -LiteralPath $backup; Write-Host '已恢复 Scoop 更新地址。' }
    else { Write-Host '已保存。下次 scoop update 时使用新源。' }
}
