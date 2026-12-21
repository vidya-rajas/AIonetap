module_doctor() {
    local name ram
    echo "  $platform · Bash $BASH_VERSION"
    df -Ph "$HOME" | awk 'END {print "  主目录可用空间  " $4}'
    if [[ -r /proc/meminfo ]]; then
        ram=$(awk '/^MemTotal:/ {print int($2/1024); exit}' /proc/meminfo)
    elif [[ "$runtime_os" == darwin ]]; then
        ram=$(($(sysctl -n hw.memsize)/1048576))
    fi
    [[ -z "$ram" ]] || echo "  内存  $ram MiB"
    printf '  系统命令  '
    for name in brew apt dnf yum pacman apk npm pnpm pip pip3 uv git node curl tar codex claude pi omp dsh ollama; do
        type -P "$name" >/dev/null && printf '%s  ' "$name"
    done
    echo
    for name in curl tar; do command -v "$name" >/dev/null || echo "  缺少 $name，在线安装需要此命令。"; done
    if [[ -n "$PIP_INDEX_URL$npm_config_registry$NPM_CONFIG_REGISTRY" ]]; then echo '  环境变量可能覆盖默认源。'; fi
    echo "  托管目录  $runtime_root"
    for name in llama qwen codex claude node switch pi omp dsh; do
        if ! bundle_info "$name"; then echo "  $platform 暂无 $name 预编译包"; continue; fi
        if installed_path >/dev/null; then echo "  已就绪  $name  $version"
        elif [[ -d "$bundle_dir" ]]; then echo "  需检查  $name  目录不完整"; fi
    done
}
