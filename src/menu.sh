startup=$STARTAI_RUN # route by id
if [[ -n "$startup" ]]; then
    case "$startup" in
@@DIRECT@@
        *) echo '未知模块，请检查 STARTAI_RUN。' ;;
    esac
    exit $?
fi
while :; do
    printf '\n  startAIonetap  /  2.6\n'
    [[ "$preview" == 1 ]] && echo '  预览模式 · 不下载、不写配置、不打开浏览器'
    cat <<'MENU'
@@MENU@@
  0  退出
MENU
    ask '输入编号，回车运行 @@DEFAULT@@'
    [[ -n "$answer" ]] || answer=@@DEFAULT@@
    case "$answer" in
@@ROUTES@@
        0) exit 0 ;;
        *) echo '请输入菜单编号。' ;;
    esac
done
)
