module_providers() {
    local kind name link model cc cx sample domain query index url pattern
    local labels=() entries=() models=() claude=() codex=() examples=()
    echo '  CC Switch  ·  预设供应商  ·  第三方站点需自行核实'
    echo '  1  第三方中转    2  聚合平台    3  自定义网址    0  返回'
    ask '输入编号或直接搜索站名'
    query=$answer
    [[ -n "$query" && "$query" != 0 ]] || return 0
    if [[ "$query" == 3 ]]; then
        ask '输入站点域名或 HTTPS 网址（不含参数和密钥），回车取消'
        [[ -n "$answer" ]] || return 0
        url="$answer"
        [[ "$url" == https://* ]] || url="https://$url"
        pattern='^https://([a-zA-Z0-9]([a-zA-Z0-9-]{0,61}[a-zA-Z0-9])?\.)+[a-zA-Z]{2,63}(:([1-9][0-9]{0,4}))?(/[a-zA-Z0-9._~/-]*)?$'
        if [[ ! "$url" =~ $pattern ]] || (( ${BASH_REMATCH[4]:-0} > 65535 )); then
            echo '网址无效。请使用 HTTPS 域名，不含账号、参数或片段。'
            return
        fi
        echo '在该站的令牌管理和模型列表页查找密钥、接口地址及模型 ID。请勿在终端粘贴密钥。'
        open_url "$url"
        return
    fi
    shopt -s nocasematch
    while IFS='|' read -r kind name link model cc cx sample; do
        [[ "$kind" == third_party || "$kind" == aggregator ]] || continue
        case "$query" in
            1) [[ "$kind" == third_party ]] || continue ;;
            2) [[ "$kind" == aggregator ]] || continue ;;
            *) [[ "$name" == *"$query"* ]] || continue ;;
        esac
        domain=${link#https://}
        labels+=("$name  ${domain%%/*}")
        entries+=("$link"); models+=("$model")
        claude+=("$cc"); codex+=("$cx"); examples+=("$sample")
    done <<< "$catalog"
    shopt -u nocasematch
    if ((${#labels[@]} == 0)); then echo '未找到站点，可用自定义网址。'; return; fi
    choose '选择服务商' "${labels[@]}" || return 0
    echo '请核对域名，在网站登录、创建 API Key 并查看可用模型。'
    open_url "${entries[index]}"
    [[ -z "${models[index]}" ]] || open_url "${models[index]}"
    [[ -z "${claude[index]}" ]] || echo "Claude Code 接口  ${claude[index]}"
    [[ -z "${codex[index]}" ]] || echo "Codex 接口  ${codex[index]}"
    [[ -z "${examples[index]}" ]] || echo "Codex 预设模型示例  ${examples[index]}（权限以控制台为准）"
    echo '把密钥和模型 ID 填入 CC Switch。请勿在终端粘贴密钥。'
}
