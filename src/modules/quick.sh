module_quick() {
    local index
    echo '  第一步  选择你想完成的事'
    choose '选择路线' '帮我问第一句 · 本机改写群通知，无需账号' '用 AI 帮我写代码 · 比较五款编程助手' '用已有的 API Key 聊天 · 可查询模型' '自由聊天 · 本机' '日常任务示例 · 写作、学习和整理' || return 0
    echo '  第二步  检查已有组件，只补齐缺少的部分'
    case "$index" in
        0) module_ideas hello ;;
        1) module_code ;;
        2) module_cloud ;;
        3) module_local ;;
        4) module_ideas ;;
    esac
}
