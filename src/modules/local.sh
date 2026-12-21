module_local() {
    echo '  本地对话  /  Qwen3 0.6B · 轻量问答，建议至少 4 GB 内存'
    echo '  使用 llama.cpp 在本机推理，不启动网络服务。输入 /exit 返回。'
    if [[ "$STARTAI_MODEL_MIRROR" == 1 ]]; then echo '  模型优先使用 hf-mirror.com，校验值与原站相同。'; fi
    resolve_tools llama qwen || return 0
    local extra=()
    if [[ -n "$1" ]]; then extra=(--temp 0 -p "$1"); fi
    echo '  正在载入模型。看到 > 后输入中文，按回车发送。输入 /exit 返回。' 
    "$tool_llama" -m "$tool_qwen" --offline -c 4096 --reasoning off --no-warmup --simple-io --log-disable --no-show-timings "${extra[@]}" ||
        echo '模型未能正常退出，请检查内存、系统库和模型文件。'
}
