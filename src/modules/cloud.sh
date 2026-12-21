module_cloud() (
    local query endpoint kind name link model cc cx sample index temp
    local options=() endpoints=()
    echo '  仅支持 HTTPS 的 OpenAI 兼容 Chat Completions 接口。'
    echo '  选 2 可先到服务商网站获取密钥。只在独立的隐藏输入提示下输入密钥。'
    answer=$STARTAI_ENDPOINT
    if [[ -z "$answer" ]]; then ask '输入站名、HTTPS API 根地址，或输入 ? 打开中转站目录'; fi
    if [[ "$answer" == '?' ]]; then
        module_providers
        ask '输入站名或 HTTPS API 根地址，回车返回'
    fi
    query=$answer
    [[ -n "$query" ]] || return 0
    if [[ "$query" == https://* ]]; then endpoint=$query
    else
        shopt -s nocasematch
        while IFS='|' read -r kind name link model cc cx sample; do
            [[ "$kind" == third_party || "$kind" == aggregator ]] || continue
            [[ -n "$cx" && "$name" == *"$query"* ]] || continue
            options+=("$name  $cx"); endpoints+=("$cx")
        done <<< "$catalog"
        shopt -u nocasematch
        if ((${#options[@]} == 0)); then echo '没有匹配的接口，请自行填写服务商提供的 API 根地址。'; return; fi
        choose '选择接口' "${options[@]}" || return 0
        endpoint=${endpoints[index]}
    fi
    [[ "$endpoint" =~ ^https://[a-zA-Z0-9.-]+\.[a-zA-Z]{2,63}(:[0-9]{1,5})?(/[a-zA-Z0-9._~/-]*)?$ ]] || { echo '无效 HTTPS 地址。'; return; }
    echo "  目标  $endpoint"
    resolve_tools node || return 0
    temp=$(mktemp -d) || return 1
    trap 'rm -rf -- "$temp"' EXIT
    cat > "$temp/client.cjs" <<'ENDCLIENT'
@@CLIENT@@
ENDCLIENT
    "$tool_node" "$temp/client.cjs" "$endpoint"
)
