module_switch() {
    bundle_info switch || { echo "暂不支持 $platform 上的 CC Switch CLI。"; return 1; }
    echo "  CC Switch CLI  ·  SaladDay/cc-switch-cli  ·  $version"
    echo "  $archive_name  ·  SHA-256  $digest"
    resolve_tools switch || return 0
    echo "  可执行文件  $tool_switch"
    echo '  启动后可管理编程助手的配置和密钥。已有配置请先备份。'
    ask '打开 CC Switch CLI 交互界面？[y/N]'
    if [[ "$answer" == [yY] ]]; then
        local name tool cli_path="$PATH"
        for name in codex claude node pi omp; do
            if bundle_info "$name" && tool=$(installed_path); then cli_path="${tool%/*}:$cli_path"; fi
        done
        PATH="$cli_path" "$tool_switch"
    fi
}
