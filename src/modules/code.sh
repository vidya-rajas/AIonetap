module_code() {
    local index name exe cmd title tag summary note
    local choices=() ids=() notes=()
    index=-1
    while IFS='|' read -r cmd title tag summary note; do
        if [[ "$STARTAI_ASSISTANT" == "$cmd" ]]; then index=${#ids[@]}; fi
        ids+=("$cmd")
        choices+=("$title  $tag  $summary")
        notes+=("$note")
    done <<'ASSISTANTS'
@@ASSISTANTS@@
ASSISTANTS
    if [[ -z "$STARTAI_ASSISTANT" ]]; then choose '选择编程助手' "${choices[@]}" || return 0; fi
    if ((index < 0)); then echo '不支持的编程助手。'; return 1; fi
    name="${ids[index]}"
    echo "  ${choices[index]}  ·  $name"
    echo "  ${notes[index]}"
    resolve_tools "$name" || return 0
    case "$name" in
        codex) exe=$tool_codex ;;
        claude) exe=$tool_claude ;;
        pi) exe=$tool_pi ;;
        omp) exe=$tool_omp ;;
        dsh) exe=$tool_dsh ;;
    esac
    if [[ "$name" == dsh ]]; then
        local DSH_HOME="${DSH_HOME:-${XDG_DATA_HOME:-$HOME/.local/share}/startAIonetap/dsh}"
        export DSH_HOME
    fi
    echo "  启动文件  $exe"
    "$exe" --version || { echo '版本检测失败，请检查工具和系统依赖。'; return 1; }
    echo "  工作目录  $PWD"
    echo '  只在可信项目中启动。首次使用请按工具提示登录或设置模型。'
    ask '在此目录启动编程助手？[y/N]'
    if [[ "$answer" == [yY] ]]; then
        if [[ "$name" == dsh ]]; then "$exe" web --host 127.0.0.1 --port 0
        else "$exe"; fi
    fi
}
