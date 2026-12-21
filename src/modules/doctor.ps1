function Invoke-ModuleDoctor {
    Write-Host "  Windows $platform  ·  PowerShell $($PSVersionTable.PSVersion)" -ForegroundColor Cyan
    $free = [IO.DriveInfo]::new([IO.Path]::GetPathRoot($storeRoot)).AvailableFreeSpace
    Write-Host ('  组件盘可用空间  {0:N1} GB' -f ($free / 1GB))
    try {
        $ram = (Get-CimInstance Win32_ComputerSystem -ErrorAction Stop).TotalPhysicalMemory
        Write-Host ('  物理内存  {0:N1} GB' -f ($ram / 1GB))
        if ($ram -lt 3.5GB) { Write-Host '  内存较小，建议使用云端对话。' }
    } catch { Write-Host '  无法读取内存信息。' }
    $found = @()
    foreach ($id in 'winget','scoop','npm','pnpm','pip','pip3','uv','git','node','curl','tar','codex','claude','pi','omp','dsh','ollama') {
        if (Find-Program $id) { $found += $id }
    }
    Write-Host "  系统命令  $($found -join '  ')"
    if ('tar' -notin $found) { Write-Host '  缺少 tar.exe，无法解压组件。' }
    if ('git' -notin $found) { Write-Host '  未找到 Git，使用编程助手前建议安装。' }
    if ($env:PIP_INDEX_URL -or $env:npm_config_registry) { Write-Host '  存在可能覆盖默认源的环境变量。' }
    if ($platform -eq 'unsupported') { Write-Host '  此架构没有预编译组件。' ; return }
    Write-Host "  托管目录  $storeRoot"
    foreach ($id in 'llama','qwen','codex','claude','node','switch','scoopcore','pi','omp','dsh') {
        if ($id -in 'switch','dsh' -and $platform -ne 'win-x64') { continue }
        $b = Get-Bundle $id
        if ($scoopTools -and $scoopTools.Contains($id) -and (Find-Installed (Get-ScoopBundle $b))) {
            Write-Host "  Scoop 已就绪  $id  $($b.Version)"
        }
        if (Find-Installed $b) { Write-Host "  已就绪  $id  $($b.Version)" }
        elseif (Test-Path -LiteralPath $b.Dir) { Write-Host "  需检查  $id  目录不完整" }
    }
    Write-Host '  本地对话无需预装开发环境。选择 4 即可开始。'
}
