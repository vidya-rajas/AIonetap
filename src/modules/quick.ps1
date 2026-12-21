function Invoke-ModuleQuick {
    Write-Host '  第一步  选择你想完成的事' -ForegroundColor Cyan
    $i = Select-MenuItem @('帮我问第一句 · 本机改写群通知，无需账号','用 AI 帮我写代码 · 比较五款编程助手','用已有的 API Key 聊天 · 可查询模型','自由聊天 · 本机','日常任务示例 · 写作、学习和整理') '选择路线'
    if ($i -lt 0) { return }
    Write-Host '  第二步  检查已有组件，只补齐缺少的部分' -ForegroundColor Cyan
    switch ($i) {
        0 { Invoke-ModuleIdeas hello }
        1 { Invoke-ModuleCode }
        2 { Invoke-ModuleCloud }
        3 { Invoke-ModuleLocal }
        4 { Invoke-ModuleIdeas }
    }
}
