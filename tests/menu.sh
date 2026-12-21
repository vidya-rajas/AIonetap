#!/usr/bin/env bash
# Isolated integration checks using shell functions, no browser and no downloads.
set -e
cd "$(dirname "$0")/.."
tmp_test=$(mktemp -d)
trap 'rm -rf -- "$tmp_test"' EXIT
export HOME="$tmp_test" XDG_STATE_HOME="$tmp_test/state"
unset npm_config_registry NPM_CONFIG_REGISTRY STARTAI_PREVIEW
uname() { if [[ "$1" == -s ]]; then echo "$os_test"; else echo "$cpu_test"; fi; }
for pair in 'Linux x86_64 linux-x64-musl.tar.gz' 'Linux aarch64 linux-arm64-musl.tar.gz' 'Darwin arm64 darwin-arm64.tar.gz'; do
    read -r os_test cpu_test expected <<< "$pair"
    result=$(STARTAI_PREVIEW=1; source site/start.sh <<< $'1\n0')
    [[ "$result" == *"$expected"* ]]
done
os_test=Linux
cpu_test=x86_64
xdg-open() { printf '%s\n' "$1" >> "$tmp_test/pages"; }
source site/start.sh <<< $'2\nopenrouter\n1\n2\n3\nhttps://user:pass@example.org\n2\n3\nexample.org/test\n0' > "$tmp_test/ui"
[[ "$(cat "$tmp_test/pages")" == $'https://openrouter.ai/settings/keys\nhttps://openrouter.ai/models\nhttps://example.org/test' ]]
npm() {
    [[ "$1" == config && "$3" == registry ]] || return 1
    case "$2" in
        get) cat "$tmp_test/registry" ;;
        set) printf '%s\n' "$4" > "$tmp_test/registry" ;;
        *) return 1 ;;
    esac
}
curl() { printf '%s\n' "$payload"; }
printf '%s\n' 'https://old.example.org/' > "$tmp_test/registry"
payload='unavailable'
source site/start.sh <<< $'3\n1\n1\ny\n0' > "$tmp_test/ui"
[[ "$(cat "$tmp_test/registry")" == https://old.example.org/ ]]
payload='{"name":"is-number"}'
source site/start.sh <<< $'3\n1\n1\ny\n0' > "$tmp_test/ui"
[[ "$(cat "$tmp_test/registry")" == https://repo.nju.edu.cn/npm/ ]]
source site/start.sh <<< $'3\n1\n2\ny\n3\n1\n3\ny\n0' > "$tmp_test/ui"
[[ "$(cat "$tmp_test/registry")" == https://old.example.org/ ]]
[[ ! -e "$XDG_STATE_HOME/startAIonetap/npm.registry" ]]
os_test=Linux
cpu_test=x86_64
result=$(STARTAI_PREVIEW=1 STARTAI_RUN=local; source site/start.sh)
[[ "$result" == *'llama'* && "$result" == *'qwen'* ]]
result=$(STARTAI_PREVIEW=1; source site/start.sh <<< $'9\n3\nopenrouter\n1\n0')
[[ "$result" == *'https://openrouter.ai/api/v1'* ]]
result=$(STARTAI_PREVIEW=1 STARTAI_RUN=ideas STARTAI_STARTER=hello; source site/start.sh)
[[ "$result" == *'礼貌的群通知'* && "$result" == *'可以追问'* ]]
export STARTAI_CACHE="$tmp_test/cache" STARTAI_OFFLINE=1 XDG_DATA_HOME="$tmp_test/appdata"
mkdir "$STARTAI_CACHE"
printf 'broken' > "$STARTAI_CACHE/llama-b13559-bin-ubuntu-x64.tar.gz"
result=$(source site/start.sh <<< $'4\ny\n0')
[[ "$result" == *'校验失败'* && ! -d "$XDG_DATA_HOME/startAIonetap/tools/llama-b13559-linux-x64" ]]
echo 'OK architecture, browser, mirror probe, change, restore'
# Exercise the full install and cleanup path with tiny local fixtures.
unset STARTAI_PREVIEW
mkdir -p "$tmp_test/fake/bin"
printf '#!/usr/bin/env bash\necho OK-FAKE-LLAMA\n' > "$tmp_test/fake/bin/llama-cli"
fakeArchive="$STARTAI_CACHE/llama-b13559-bin-ubuntu-x64.tar.gz"
fakeModel="$STARTAI_CACHE/Qwen3-0.6B-Q8_0.gguf"
tar -czf "$fakeArchive" -C "$tmp_test/fake" bin
printf 'fixture' > "$fakeModel"
digest_of() {
    if command -v sha256sum >/dev/null; then sha256sum < "$1" | cut -d' ' -f1
    else shasum -a 256 < "$1" | cut -d' ' -f1; fi
}
sed -E "s/^(llama\\|linux-x64\\|[^|]+\\|[^|]+\\|[^|]+\\|)[a-f0-9]+/\\1$(digest_of "$fakeArchive")/;s/^(qwen\\|all\\|[^|]+\\|[^|]+\\|[^|]+\\|)[a-f0-9]+/\\1$(digest_of "$fakeModel")/" site/start.sh > "$tmp_test/script.sh"
result=$(source "$tmp_test/script.sh" <<< $'4\ny\n4\n8\n1\nREMOVE\n0')
[[ "$result" == *'OK-FAKE-LLAMA'* && "$result" == *'复用'* && "$result" == *'组件已移除'* ]]
[[ ! -d "$XDG_DATA_HOME/startAIonetap/tools/llama-b13559-linux-x64" ]]
echo 'OK cached install, reuse, removal'

