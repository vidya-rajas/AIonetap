#!/usr/bin/env bash
# Keep the entire program in a subshell so curl | bash reads it before prompting.
(
if [[ -z "$BASH_SOURCE" ]]; then
    exec </dev/tty || { echo '请在交互终端中运行。' >&2; exit 1; }
fi
preview=$STARTAI_PREVIEW
catalog=$(cat <<'CATALOG'
@@CATALOG@@
CATALOG
)

ask() {
    printf '%s > ' "$1"
    IFS= read -r answer || exit 0
    answer=${answer%$'\r'}
}

choose() {
    local prompt="$1" n=0 label
    shift
    for label in "$@"; do
        n=$((n+1))
        printf '  %d  %s\n' "$n" "$label"
    done
    echo '  0  返回'
    while :; do
        ask "$prompt"
        [[ "$answer" == 0 ]] && return 1
        if [[ "$answer" =~ ^[1-9][0-9]{0,2}$ ]] && ((answer <= n)); then
            index=$((answer-1))
            return 0
        fi
        echo '请输入菜单中的编号。'
    done
}

open_url() {
    printf '  %s\n' "$1"
    [[ "$preview" == 1 ]] && return
    case "$(uname -s)" in
        Darwin) open "$1" ;;
        *) xdg-open "$1" ;;
    esac || echo '无法启动浏览器，请复制上方网址手动打开。'
}
