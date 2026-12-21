valid_registry() {
    [[ "$1" == unset || "$1" =~ ^https?://[a-zA-Z0-9.-]+(:[0-9]+)?(/[a-zA-Z0-9._~/-]*)?$ ]]
}

get_registry() {
    local value
    if [[ "$group" == pypi ]]; then
        if ! value=$("$tool" config --user get global.index-url 2>&1); then
            [[ "$value" == *'No such key'* ]] || return 1
            value=unset
        fi
    else
        value=$("$tool" config get registry "$scope" 2>/dev/null) || return 1
    fi
    case "$value" in null|undefined|'') value=unset ;; esac
    valid_registry "$value" || return 1
    printf '%s' "$value"
}

set_registry() {
    if [[ "$group" == pypi ]]; then
        if [[ "$1" == unset ]]; then "$tool" config --user unset global.index-url
        else "$tool" config --user set global.index-url "$1"; fi
    else
        if [[ "$1" == unset ]]; then "$tool" config delete registry "$scope"
        else "$tool" config set registry "$1" "$scope"; fi
    fi
}

change_registry() (
    umask 077
    local old
    if [[ "$group" == npm && -n "$npm_config_registry$NPM_CONFIG_REGISTRY" ]]; then
        echo '请先解除 npm_config_registry 环境变量覆盖。'; return 1
    fi
    if [[ "$group" == pypi && -n "$PIP_INDEX_URL" ]]; then
        echo '注意，PIP_INDEX_URL 可能优先于用户配置。'
    fi
    if [[ "$restore" == 0 ]]; then
        echo '正在检查镜像…'
        local probe='pip/' pattern='pip-[0-9]' content
        if [[ "$group" == npm ]]; then
            probe='is-number'; pattern='"name"[[:space:]]*:[[:space:]]*"is-number"'
        fi
        if ! content=$(curl -fsSL --proto '=https' --proto-redir '=https' --max-time 12 "$target$probe") ||
           ! [[ "$content" =~ $pattern ]]; then
            echo '目标镜像未返回有效包信息，未更改配置。请改选其他镜像。'
            return 1
        fi
    fi
    mkdir -p "$state" && cd "$state" || return 1
    old=$(get_registry) || { echo '无法读取源，或原源包含认证信息、特殊格式。'; return 1; }
    if [[ "$old" != "$target" ]]; then
        if [[ "$restore" == 0 && ! -f "$backup" ]]; then
            (set -C; printf '%s\n' "$old" > "$backup") || return 1
        fi
        set_registry "$target" || return 1
        [[ "$(get_registry)" == "$target" ]] || { echo '写入后读回不一致，已保留备份。'; return 1; }
    fi
    if [[ "$restore" == 1 ]]; then
        rm -- "$backup" || return 1
        echo '原配置已恢复。'
    else
        echo '已确认用户级默认源。再次选择此工具可恢复。'
    fi
)

module_mirrors() {
    local tool kind name url group index state backup target key scope restore=0
    local detected=() choices=() labels=() urls=()
    for tool in brew apt apt-get dnf yum pacman zypper apk snap flatpak port npm pnpm yarn bun pip pip3 uv pipx conda cargo dotnet; do
        command -v "$tool" >/dev/null 2>&1 || continue
        detected+=("$tool")
        case "$tool" in
            npm|pnpm|pip) choices+=("$tool") ;;
            pip3) command -v pip >/dev/null || choices+=("$tool") ;;
        esac
    done
    echo "已检测到  ${detected[*]}"
    if ((${#choices[@]} == 0)); then
        echo '未找到支持永久换源的 npm、pnpm 或 pip。'; return
    fi
    echo '将永久修改所选工具的当前用户配置。项目配置或环境变量可能覆盖默认源。'
    if [[ -n "$STARTAI_MANAGER" ]]; then
        for index in "${!choices[@]}"; do [[ "${choices[index]}" == "$STARTAI_MANAGER" ]] && break; done
        [[ "${choices[index]}" == "$STARTAI_MANAGER" ]] || { echo '未检测到指定包管理器。'; return 1; }
    else
        choose '选择包管理器' "${choices[@]}" || return 0
    fi
    tool=${choices[index]}
    key=$tool
    case "$tool" in
        npm) group=npm; scope=--location=user ;;
        pnpm) group=npm; scope=--global ;;
        pip*) group=pypi; key=pip ;;
    esac
    while IFS='|' read -r kind name url; do
        [[ "$kind" == "$group" ]] || continue
        labels+=("$name  $url"); urls+=("$url")
    done <<< "$catalog"
    if [[ "$STARTAI_SOURCE" == restore ]]; then
        index=${#urls[@]}
    elif [[ -n "$STARTAI_SOURCE" ]]; then
        for index in "${!urls[@]}"; do [[ "${urls[index]}" == "$STARTAI_SOURCE" ]] && break; done
        [[ "${urls[index]}" == "$STARTAI_SOURCE" ]] || { echo '镜像不在当前清单中。'; return 1; }
    else
        choose '选择 MirrorZ 镜像或恢复' "${labels[@]}" '恢复首次换源前的配置' || return 0
    fi
    state="${XDG_STATE_HOME:-$HOME/.local/state}/startAIonetap"
    backup="$state/$key.registry"
    if ((index == ${#urls[@]})); then
        restore=1
        [[ -f "$backup" ]] || { echo '尚无备份。'; return; }
        target=$(cat "$backup") || return 1
    else
        target=${urls[index]}
    fi
    valid_registry "$target" || { echo '配置值无效。'; return; }
    echo "$tool  →  $target  （用户级永久设置）"
    [[ "$preview" == 1 ]] && return
    ask '确认写入？[y/N]'
    [[ "$answer" == [yY] ]] || return 0
    change_registry || echo '未能确认换源，请检查配置、权限和工具版本。'
}
