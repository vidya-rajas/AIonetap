module_ideas() {
    local index=-1 id label question follow preset="$1"
    local labels=() questions=() followups=()
    [[ -n "$preset" ]] || preset="$STARTAI_STARTER"
    while IFS='|' read -r id label question follow; do
        if [[ "$id" == "$preset" ]]; then index=${#labels[@]}; fi
        labels+=("$label")
        questions+=("$question")
        followups+=("$follow")
    done <<'STARTERS'
@@STARTERS@@
STARTERS
    if [[ -z "$preset" ]]; then choose '选一个本机示例' "${labels[@]}" || return 0; fi
    if ((index < 0)); then echo '未找到这个示例。'; return 1; fi
    printf '  %s  ·  本机示范，不调用收费接口\n  将自动提问  %s\n  可以追问  %s\n' "${labels[index]}" "${questions[index]}" "${followups[index]}"
    module_local "${questions[index]}"
}
