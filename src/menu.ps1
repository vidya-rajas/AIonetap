$startup = $env:STARTAI_RUN # route by id
if ($startup) {
    try {
        switch ($startup) {
@@DIRECT@@
            default { Write-Host '未知模块，请检查 STARTAI_RUN。' }
        }
    } catch { throw $_.Exception.Message }
    return
}
$menu = @'
@@MENU@@
'@
while ($true) {
    Write-Host ''
    Write-Host '  startAIonetap  /  2.6' -ForegroundColor Cyan
    if ($preview) { Write-Host '  预览模式 · 不下载、不写配置、不打开浏览器' -ForegroundColor Yellow }
    Write-Host $menu
    Write-Host '  0  退出'
    try {
        $choice = Read-Choice '输入编号，回车运行 @@DEFAULT@@'
        if (!$choice) { $choice = '@@DEFAULT@@' }
        if ($choice -eq '0') { return }
        switch ($choice) {
@@ROUTES@@
            default { Write-Host '请输入菜单编号。' }
        }
    } catch [System.OperationCanceledException] { return }
    catch { Write-Host $_.Exception.Message -ForegroundColor Yellow }
}
}
