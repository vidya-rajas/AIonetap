# Scoop runs in a separate process with its own root, config, global directory and cache.
$scoopHome = Join-Path $env:LOCALAPPDATA 'startAIonetap\scoop'
$scoopTools = [ordered]@{switch='CC Switch CLI';codex='Codex CLI';claude='Claude Code';node='Node.js';pi='Pi';omp='Oh My Pi';dsh='DeepSeek Harness'}
if ($platform -ne 'win-x64') { $scoopTools.Remove('switch'); $scoopTools.Remove('dsh') }

function Get-ScoopBundle($Bundle) {
    $copy = $Bundle.Clone()
    $copy.Dir = Join-Path $scoopHome "apps\startai-$($copy.Id)\$($copy.Version)"
    return $copy
}

function Invoke-PrivateScoop($Engine,[string[]]$Arguments) {
    $saved = @{}
    $settings = @{
        SCOOP=$scoopHome
        SCOOP_GLOBAL=(Join-Path $scoopHome 'global')
        SCOOP_CACHE=(Join-Path $scoopHome 'cache')
        XDG_CONFIG_HOME=(Join-Path $scoopHome 'config')
    }
    try {
        foreach ($key in $settings.Keys) {
            $saved[$key] = [Environment]::GetEnvironmentVariable($key)
            [Environment]::SetEnvironmentVariable($key,$settings[$key])
        }
        $config = Join-Path $settings.XDG_CONFIG_HOME 'scoop'
        $null = New-Item -ItemType Directory -Force -Path $config
        foreach ($folder in 'shims','buckets','apps','cache') {
            $null = New-Item -ItemType Directory -Force -Path (Join-Path $scoopHome $folder)
        }
        $cfg = @{aria2_enabled=$false; no_junction=$true; last_update=[DateTime]::Now.ToString('o')}
        [IO.File]::WriteAllText((Join-Path $config 'config.json'),($cfg | ConvertTo-Json))
        $ps = Join-Path $env:SystemRoot 'System32\WindowsPowerShell\v1.0\powershell.exe'
        & $ps -NoLogo -NoProfile -NonInteractive -ExecutionPolicy RemoteSigned -File $Engine @Arguments | Out-Host
        if ($LASTEXITCODE -ne 0) { throw "Scoop 操作失败，退出码 $LASTEXITCODE。" }
    } finally {
        foreach ($key in $saved.Keys) { [Environment]::SetEnvironmentVariable($key,$saved[$key]) }
    }
}

function Install-ScoopPackage($Engine,$Bundle) {
    # Feed Scoop only a local file. The built-in tar handles both npm tarballs and zip files.
    $temp = Join-Path $scoopHome ([guid]::NewGuid().ToString('N'))
    $null = New-Item -ItemType Directory -Path $temp -Force
    try {
        $file = Join-Path $temp 'bundle.bin'
        Receive-Archive $Bundle $file
        $hash = $Bundle.Hash
        if ($hash.Length -eq 128) { $hash = "sha512:$hash" }
        $manifest = @{
            version=$Bundle.Version
            description=$scoopTools[$Bundle.Id]
            url=([uri]::new($file)).AbsoluteUri
            hash=$hash
            installer=@{script=@(
                '& "$env:SystemRoot\System32\tar.exe" -xf "$dir\bundle.bin" -C $dir'
                'if ($LASTEXITCODE -ne 0) { throw "tar extraction failed" }'
                'Remove-Item -LiteralPath "$dir\bundle.bin"'
            )}
        }
        if ($Bundle.Id -eq 'omp') {
            $manifest.installer.script = @('Rename-Item -LiteralPath "$dir\bundle.bin" -NewName "omp.exe"')
        }
        $path = Join-Path $temp "startai-$($Bundle.Id).json"
        [IO.File]::WriteAllText($path,($manifest | ConvertTo-Json -Depth 5))
        Invoke-PrivateScoop $Engine @('install','--no-update-scoop','--independent','--no-cache',$path)
        $exe = Get-ChildItem -LiteralPath $Bundle.Dir -Filter $Bundle.File -File -Recurse | Select-Object -First 1
        if (!$exe -or !(Test-Path -LiteralPath (Join-Path $Bundle.Dir 'scoop-install.json'))) { throw 'Scoop 未完成安装，请在包管理菜单检查。' }
        $relative = $exe.FullName.Substring($Bundle.Dir.Length+1)
        [IO.File]::WriteAllLines((Join-Path $Bundle.Dir '.startai'),[string[]]@($Bundle.Hash,$relative))
        Write-Host "  已就绪  $($exe.FullName)" -ForegroundColor Green
    } finally { Remove-Item -LiteralPath $temp -Recurse -Force }
}

function Invoke-ModuleScoop {
    if ($platform -eq 'unsupported') { throw '当前平台不支持 Scoop。' }
    $core = Get-Bundle 'scoopcore'
    $engine = Find-Installed $core
    Write-Host "  Scoop  $($core.Version)  ·  独立目录  $scoopHome"
    if ($engine) { Write-Host '  核心已安装' }
    else { Write-Host "  首次操作需核心  约 $($core.Size) MB  ·  $(Get-SourceLabel $core)" }
    Write-Host '  不更改系统 PATH 或已有 Scoop。安装后可在模块 1、5、6 直接使用。'
    $names = @($scoopTools.Keys)
    $labels = foreach ($id in $names) {
        $b = Get-ScoopBundle (Get-Bundle $id)
        $state = if (Find-Installed $b) { '已安装' }
            elseif (Test-Path -LiteralPath (Split-Path $b.Dir)) { '需检查或移除旧版' }
            else { "约 $($b.Size) MB  ·  $(Get-SourceLabel $b)" }
        "$($scoopTools[$id])  $($b.Version)  ·  $state"
    }
    if ($env:STARTAI_SCOOP_APP -eq 'status') { $labels | ForEach-Object { Write-Host "  $_" }; return }
    if ($env:STARTAI_SCOOP_APP) {
        $i = [array]::IndexOf($names,$env:STARTAI_SCOOP_APP)
        if ($i -lt 0) { throw '不支持此 Scoop 包。' }
        Write-Host "  $($labels[$i])"
    } elseif ($preview) { $labels | ForEach-Object { Write-Host "  $_" }; return }
    else { $i = Select-MenuItem $labels '选择要安装或移除的工具' }
    if ($i -lt 0 -or $preview) { return }
    $id = $names[$i]
    $original = Get-Bundle $id
    $b = Get-ScoopBundle $original
    $folder = Split-Path $b.Dir
    foreach ($entry in @($scoopHome,(Join-Path $scoopHome 'apps'),$folder)) {
        if ((Test-Path -LiteralPath $entry) -and
            ((Get-Item -LiteralPath $entry -Force).Attributes -band [IO.FileAttributes]::ReparsePoint)) {
            throw "Scoop 目录为链接，已停止操作  $entry"
        }
    }
    $remove = Test-Path -LiteralPath $folder
    if ($remove) {
        $dir = Get-Item -LiteralPath $folder -Force
        if (($dir.Attributes -band [IO.FileAttributes]::ReparsePoint) -or
            !(Get-ChildItem -LiteralPath $folder -Directory | Where-Object { Test-Path -LiteralPath (Join-Path $_.FullName 'scoop-manifest.json') })) {
            throw "目录不完整，请检查 $folder"
        }
        Write-Host "  将由 Scoop 移除此包的全部版本  $folder"
        if ((Read-Choice '输入 REMOVE 确认') -cne 'REMOVE') { return }
    } else {
        $free = [IO.DriveInfo]::new([IO.Path]::GetPathRoot($scoopHome)).AvailableFreeSpace
        if ($free -lt (($b.Size * 5 + 100) * 1MB)) { throw '空间不足，请为下载和解压预留空间。' }
        if (Find-Installed $original) { Write-Host '  已有独立安装版本。Scoop 会另装一份并优先使用。' }
        if ((Read-Choice '用独立 Scoop 安装所选工具？[y/N]') -ne 'y') { return }
    }
    if (!$engine) { Install-Bundle $core; $engine = Find-Installed $core }
    if (!$engine) { throw 'Scoop 核心不可用。' }
    if ($remove) {
        Invoke-PrivateScoop $engine @('uninstall',"startai-$id")
        if (Test-Path -LiteralPath $b.Dir) { throw 'Scoop 未完成移除。' }
        Write-Host '  包已移除。'
    } else {
        Install-ScoopPackage $engine $b
    }
}
