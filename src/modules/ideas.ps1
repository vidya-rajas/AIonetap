function Invoke-ModuleIdeas ([string]$Preset) {
    $rows = @'
@@STARTERS@@
'@ -split '\r?\n'
    if (!$Preset) { $Preset = $env:STARTAI_STARTER }
    if ($Preset) {
        $row = $rows | Where-Object { ($_ -split '\|')[0] -ceq $Preset } | Select-Object -First 1
        if (!$row) { throw '未找到这个示例。' }
    } else {
        $i = Select-MenuItem @($rows | ForEach-Object { ($_ -split '\|')[1] }) '选一个本机示例'
        if ($i -lt 0) { return }
        $row = $rows[$i]
    }
    $id,$title,$question,$follow = $row -split '\|'
    Write-Host "  $title  ·  本机示范，不调用收费接口"
    Write-Host "  将自动提问  $question"
    Write-Host "  可以追问  $follow"
    Invoke-ModuleLocal $question
}
