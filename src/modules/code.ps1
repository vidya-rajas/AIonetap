function Invoke-ModuleCode {
    $rows = @'
@@ASSISTANTS@@
'@ -split '\r?\n'
    $ids = @($rows | ForEach-Object { ($_ -split '\|')[0] })
    if ($env:STARTAI_ASSISTANT) {
        $i = [array]::IndexOf($ids,$env:STARTAI_ASSISTANT)
        if ($i -lt 0) { throw '不支持的编程助手。' }
    } else {
        $i = Select-MenuItem @($rows | ForEach-Object { ($_ -split '\|')[1,2,3] -join '  ' }) '选择编程助手'
    }
    if ($i -lt 0) { return }
    $name,$title,$tag,$summary,$note = $rows[$i] -split '\|'
    Write-Host "  $title  ·  $name  ·  $tag"
    Write-Host "  $summary"
    Write-Host "  $note"
    if ($name -in 'claude','pi' -and !(Find-Program 'git') -and !$preview -and $env:STARTAI_OFFLINE -ne '1') {
        if ((Read-Choice '打开 Git for Windows 下载页？[y/N]') -eq 'y') { Open-WebPage 'https://git-scm.com/download/win' }
    }
    if ($name -eq 'dsh' -and $platform -eq 'win-arm64') {
        $exe = Find-Program 'dsh'
        if (!$exe) { throw '此版没有 Windows ARM64 的 dsh 包。可复用已安装的 dsh。' }
        if ($preview) { Write-Host "  $exe"; return }
    } else {
        $paths = Resolve-Tools @($name)
        if (!$paths) { return }
        $exe = $paths[$name]
    }
    Write-Host "  启动文件  $exe"
    $oldHome = $env:DSH_HOME
    try {
        if ($name -eq 'dsh' -and !$oldHome) { $env:DSH_HOME = Join-Path $env:LOCALAPPDATA 'startAIonetap\dsh' }
        # Keep the version probe away from the caller's project and system directory.
        Push-Location -LiteralPath (Split-Path -LiteralPath $exe)
        try { & $exe --version } finally { Pop-Location }
        if ($LASTEXITCODE -ne 0) { throw '版本检测失败，请检查工具和系统依赖。' }
        Write-Host "  当前工作目录  $($PWD.Path)"
        Write-Host '  编程助手可以读写文件。只选择可信项目，首次使用按提示登录。'
        $choice = Read-Choice '输入 1 新建练习目录，2 选择已有项目，3 使用当前目录，回车取消'
        if ($choice -eq '1') {
            $project = Join-Path $env:LOCALAPPDATA ('startAIonetap\projects\practice-' + [guid]::NewGuid().ToString('N').Substring(0,8))
        } elseif ($choice -in '2','3') {
            $inputPath = if ($choice -eq '2') { (Read-Choice '粘贴项目文件夹路径').Trim('"') } else { $PWD.Path }
            if (!$inputPath) { return }
            $item = Get-Item -LiteralPath $inputPath -Force
            if (!$item.PSIsContainer -or $item.PSProvider.Name -ne 'FileSystem' -or !$item.Parent) { throw '请选具体项目文件夹。' }
            $project = $item.FullName
            for ($dir=$item; $dir; $dir=$dir.Parent) {
                if ($dir.FullName -eq $env:SystemRoot -or ($dir.Attributes -band [IO.FileAttributes]::ReparsePoint)) {
                    throw '请在 Windows 系统目录和链接目录以外，选择一个真实的项目文件夹。'
                }
            }
        } else { return }
        Write-Host "  将使用  $project"
        if ((Read-Choice '确认在这里启动？[y/N]') -ne 'y') { return }
        if ($choice -eq '1') { $null = New-Item -ItemType Directory -Path $project }
        Push-Location -LiteralPath $project
        try {
            if ($name -eq 'dsh') {
                & $exe web --host 127.0.0.1 --port 0
            } else { & $exe }
            if ($LASTEXITCODE -ne 0) { Write-Host "  $title 已退出，代码 $LASTEXITCODE。" }
        } finally { Pop-Location }
    } finally { $env:DSH_HOME = $oldHome }
}
