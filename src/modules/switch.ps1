function Invoke-ModuleSwitch {
    $bundle = Get-Bundle 'switch'
    Write-Host "  CC Switch CLI  ·  SaladDay/cc-switch-cli  ·  $($bundle.Version)"
    Write-Host "  $($bundle.Archive)  ·  SHA-256  $($bundle.Hash)"
    $paths = Resolve-Tools @('switch')
    if (!$paths) { return }
    $exe = $paths['switch']
    Write-Host "  可执行文件  $exe"
    Write-Host '  启动后可管理编程助手的配置和密钥。已有配置请先备份。'
    if ((Read-Choice '打开 CC Switch CLI 交互界面？[y/N]') -eq 'y') {
        $oldPath = $env:PATH
        try {
            foreach ($name in 'codex','claude','node','pi','omp') {
                $tool = Find-ManagedTool (Get-Bundle $name)
                if ($tool) { $env:PATH = (Split-Path $tool) + ';' + $env:PATH }
            }
            & $exe
            if ($LASTEXITCODE -ne 0) { throw "CC Switch CLI 已退出，代码 $LASTEXITCODE。" }
        } finally { $env:PATH = $oldPath }
    }
}
