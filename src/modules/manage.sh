module_manage() {
    local name index
    local ids=() labels=()
    for name in llama qwen claude codex node switch pi omp dsh; do
        if bundle_info "$name" && installed_path >/dev/null; then
            ids+=("$name"); labels+=("$name  $version")
        fi
    done
    if ((${#ids[@]} == 0)); then echo '没有本版本安装的独立组件。系统工具不在此列。'; return; fi
    choose '选择需要移除的组件' "${labels[@]}" || return 0
    bundle_info "${ids[index]}" && installed_path >/dev/null || return 1
    [[ "$runtime_root" == /* && "${bundle_dir%/*}" == "$runtime_root" && ! -L "$bundle_dir" ]] || return 1
    echo "将移除此组件及其目录内全部文件  $bundle_dir"
    [[ "$preview" != 1 ]] || return 0
    ask '输入 REMOVE 确认'
    if [[ "$answer" == REMOVE ]]; then rm -rf -- "$bundle_dir" && echo '组件已移除。'; fi
}
