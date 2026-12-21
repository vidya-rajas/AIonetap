assets=$(cat <<'ASSETS'
@@ASSETS@@
ASSETS
)
runtime_root="${XDG_DATA_HOME:-$HOME/.local/share}/startAIonetap/tools"
case "$(uname -s)" in Darwin) runtime_os=darwin ;; Linux) runtime_os=linux ;; *) runtime_os=unsupported ;; esac
case "$(uname -m)" in arm64|aarch64) runtime_cpu=arm64 ;; amd64|x86_64) runtime_cpu=x64 ;; *) runtime_cpu=unknown ;; esac
platform=$runtime_os-$runtime_cpu

bundle_info() {
    while IFS='|' read -r tool_id target_os version mb url digest alternate previous; do
        [[ "$tool_id" == "$1" && ( "$target_os" == "$platform" || "$target_os" == all ) ]] || continue
        bundle_dir="$runtime_root/$tool_id-$version-$target_os"
        archive_name=${url##*/}
        case "$1" in
            dsh) binary=deepseek-harness-sdk-runtime-${platform/darwin/macos} ;;
            switch) binary=cc-switch ;;
            qwen) binary=model.gguf ;;
            llama) binary=llama-cli ;;
            *) binary=$1 ;;
        esac
        return 0
    done <<< "$assets"
    return 1
}

installed_path() {
    local hash path
    [[ -f "$bundle_dir/.startai" && ! -L "$bundle_dir" ]] || return 1
    { read -r hash; IFS= read -r path; } < "$bundle_dir/.startai" || return 1
    [[ ( "$hash" == "$digest" || ( -n "$previous" && "$hash" == "$previous" ) ) && "$path" != /* && "$path" != *..* &&
       "${path##*/}" == "$binary" && -f "$bundle_dir/$path" ]] || return 1
    printf '%s' "$bundle_dir/$path"
}

valid_package_url() {
    local domain
    [[ "$1" =~ ^https://([a-zA-Z0-9.-]+\.[a-zA-Z]{2,})(/[^[:space:]]*)?$ && "$1" != *\\* && "$1" != *\"* ]] || return 1
    domain=$(printf '%s' "${BASH_REMATCH[1]}" | tr '[:upper:]' '[:lower:]')
    [[ ! "$domain" =~ (^|\.)(github\.com|githubusercontent\.com|githubassets\.com|github\.io|githubapp\.com)$ ]]
}

package_sources() {
    local base="${STARTAI_MIRROR:-@@MIRROR@@}" source
    local defaults=()
    urls=()
    if [[ -n "$base" ]]; then
        if ! valid_package_url "$base" || [[ "$base" == *..* || ! "$base" =~ ^https://[a-zA-Z0-9.-]+(/[-a-zA-Z0-9._~]+)*/?$ ]]; then
            echo '无效的 HTTPS 镜像目录。' >&2
            return 1
        fi
        urls+=("${base%/}/$archive_name")
    fi
    [[ "$STARTAI_MIRROR_ONLY" != 1 ]] || return 0
    IFS=, read -r -a defaults <<< "$alternate"
    if [[ "$tool_id" == qwen && "$STARTAI_MODEL_MIRROR" == 1 ]]; then
        for source in "${defaults[@]}"; do
            if [[ "$source" == https://hf-mirror.com/* ]]; then urls+=("$source"); fi
        done
    fi
    for source in "${defaults[@]}"; do
        if [[ "$tool_id" == qwen && "$STARTAI_MODEL_MIRROR" == 1 && "$source" == https://hf-mirror.com/* ]]; then continue; fi
        urls+=("$source")
    done
}

source_label() {
    local urls=() site sep=''
    if [[ -n "$STARTAI_CACHE" && -f "$STARTAI_CACHE/$archive_name" ]]; then echo '本地缓存'; return; fi
    if [[ "$STARTAI_OFFLINE" == 1 ]]; then echo '离线缓存缺失'; return; fi
    package_sources || return 1
    if ((${#urls[@]}==0)); then echo '未设置专用镜像'; return; fi
    for site in "${urls[@]}"; do
        site=${site#https://}
        printf '%s%s' "$sep" "${site%%/*}"
        sep=' → '
    done
}

save_source() {
    local current=$1 dest=$2 result hop
    for ((hop=0;hop<7;hop++)); do
        valid_package_url "$current" || return 1
        result=$(curl -q -fS --progress-bar --proto '=https' --connect-timeout 12 --max-time 1200 \
            --speed-limit 2048 --speed-time 60 -A 'startAIonetap/2.6' -w '%{http_code} %{redirect_url}' \
            -o "$dest" "$current") || return 1
        case "$result" in
            '200 '*) return 0 ;;
            30[12378]' https://'*) current=${result#* } ;;
            *) return 1 ;;
        esac
    done
    return 1
}

verify_archive() {
    local sum bits=256
    [[ ${#digest} != 128 ]] || bits=512
    if command -v "sha${bits}sum" >/dev/null; then
        sum=$("sha${bits}sum" < "$1") || return 1
    else
        sum=$(shasum -a "$bits" < "$1") || return 1
    fi
    [[ "$sum" == "$digest "* ]]
}

fetch_archive() {
    local dest=$1 source site
    local urls=()
    if [[ -n "$STARTAI_CACHE" && -f "$STARTAI_CACHE/$archive_name" ]]; then
        echo "  使用离线文件  $archive_name"
        cp "$STARTAI_CACHE/$archive_name" "$dest" || return 1
        verify_archive "$dest" || { echo '离线文件校验失败，已停止。'; return 1; }
        return 0
    fi
    if [[ "$STARTAI_OFFLINE" == 1 ]]; then echo "缺少离线文件  $archive_name"; return 1; fi
    package_sources || return 1
    for source in "${urls[@]}"; do
        site=${source#https://}
        echo "  正在下载  ${site%%/*}  $archive_name"
        if save_source "$source" "$dest"; then
            verify_archive "$dest" && return 0
            echo '文件校验失败，已拒绝该副本。'
        else
            echo '镜像请求失败或跳转不受支持。'
        fi
    done
    echo "无可用镜像。可通过 STARTAI_CACHE 导入 $archive_name"
    return 1
}

install_bundle() (
    umask 077
    local temp payload path sum bits=256
    mkdir -p "$runtime_root" || return 1
    if [[ -e "$bundle_dir" || -L "$bundle_dir" ]]; then echo "保留已有目录  $bundle_dir"; return 1; fi
    temp=$(mktemp -d "$runtime_root/.stage.XXXXXXXX") || return 1
    trap 'rm -rf -- "$temp"' EXIT
    fetch_archive "$temp/archive" || return 1
    payload="$temp/payload"
    mkdir "$payload" || return 1
    if [[ "$tool_id" == qwen ]]; then
        mv "$temp/archive" "$payload/model.gguf" || return 1
    else
        if [[ "$tool_id" == omp ]]; then
            mv "$temp/archive" "$payload/omp" || return 1
        elif [[ "$tool_id" == dsh ]]; then
            command -v unzip >/dev/null || { echo '安装 DeepSeek Harness 需要 unzip。'; return 1; }
            unzip -q "$temp/archive" -d "$payload" || return 1
            find "$payload" -type f -name 'deepseek-harness-sdk-runtime-*' -exec chmod u+x {} + || return 1
        else
            tar -xzf "$temp/archive" -C "$payload" || return 1
        fi
    fi
    path=$(find "$payload" -type f -name "$binary" -print | head -n 1)
    [[ -f "$path" ]] || { echo '安装包目录与预期不符。'; return 1; }
    if [[ "$tool_id" != qwen ]]; then chmod u+x "$path" || return 1; fi
    printf '%s\n%s\n' "$digest" "${path#"$payload"/}" > "$payload/.startai" || return 1
    [[ ! -e "$bundle_dir" ]] && mv "$payload" "$bundle_dir" || return 1
    echo "  已校验并安装  $tool_id  $version"
)

resolve_tools() {
    local id path total=0 network=0 major free
    local missing=()
    for id in "$@"; do
        if ! bundle_info "$id"; then echo "暂不支持 $platform 上的 $id，可选择其他路线。"; return 1; fi
        path=$(installed_path) || path=''
        if [[ -z "$path" && "$id" =~ ^(codex|claude|node|pi|omp|dsh)$ ]]; then
            path=$(type -P "$id") || path=''
            if [[ "$id" == node && -n "$path" && "$preview" != 1 ]]; then
                major=$("$path" -p 'process.versions.node.split(".")[0]' 2>/dev/null) || major=0
                [[ "$major" =~ ^[0-9]+$ && "$major" -ge 20 ]] || path=''
            fi
        fi
        if [[ -n "$path" ]]; then
            echo "  复用  $id  $path"
            printf -v "tool_$id" '%s' "$path"
        else
            missing+=("$id")
            total=$((total+mb))
            if [[ -z "$STARTAI_CACHE" || ! -f "$STARTAI_CACHE/$archive_name" ]]; then network=$((network+mb)); fi
            echo "  准备  $id  $version  约 $mb MB  $(source_label)"
        fi
    done
    if ((total)); then
        echo "  安装包约 $total MB  ·  还需下载约 $network MB  ·  $runtime_root"
        [[ "$preview" != 1 ]] || return 1
        ask '仅安装以上缺少的组件？[y/N]'
        [[ "$answer" == [yY] ]] || return 1
        free=$(df -Pk "$HOME" | awk 'END{print $4}')
        if [[ "$free" =~ ^[0-9]+$ ]] && ((free < (total*3+100)*1024)); then
            echo '空间不足，请预留约三倍下载体积用于解包。'; return 1
        fi
        for id in "${missing[@]}"; do
            bundle_info "$id" && install_bundle || { echo "未完成安装  $id"; return 1; }
            path=$(installed_path) || return 1
            printf -v "tool_$id" '%s' "$path"
        done
    fi
    [[ "$preview" != 1 ]]
}
