#!/usr/bin/env bash
# Provider data from farion1231/cc-switch v4.0.59
# MIT License
# 
# Copyright (c) 2025 Jason Young
# 
# Permission is hereby granted, free of charge, to any person obtaining a copy
# of this software and associated documentation files (the "Software"), to deal
# in the Software without restriction, including without limitation the rights
# to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
# copies of the Software, and to permit persons to whom the Software is
# furnished to do so, subject to the following conditions:
# 
# The above copyright notice and this permission notice shall be included in all
# copies or substantial portions of the Software.
# 
# THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
# IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
# FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
# AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
# LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
# OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
# SOFTWARE.
# Keep the entire program in a subshell so curl | bash reads it before prompting.
(
if [[ -z "$BASH_SOURCE" ]]; then
    exec </dev/tty || { echo '请在交互终端中运行。' >&2; exit 1; }
fi
preview=$STARTAI_PREVIEW
catalog=$(cat <<'CATALOG'
aggregator|TokenPlus|https://www.tokenplus.cn/workspace||https://api.tokenplus.cn|https://api.tokenplus.cn/v1|deepseek/deepseek-v4.1-flash-1017
third_party|PackyCode|https://www.packyapi.net||https://www.packyapi.net|https://www.packyapi.net/v1|gpt-6.2-sol
third_party|APINebula|https://apinebula.cc||https://apinebula.cc|https://apinebula.cc/v1|gpt-6.2-sol
third_party|AICodeMirror|https://www.aicodemirror.net||https://api.aicodemirror.net|https://api.aicodemirror.net/v1|gpt-6.2-sol
third_party|PatewayAI|https://pateway.ai||https://api.pateway.ai|https://api.pateway.ai/v1|gpt-6.2-sol
aggregator|Modelflare|https://modelflare.dev||https://modelflare.dev|https://modelflare.dev/v1|gpt-6.2-sol
aggregator|hao.ai|https://hao.ai||https://api.hao.ai/anthropic|https://api.hao.ai/v1|openai/gpt-6.2-sol
aggregator|StringAI|https://www.string.ink||https://www.string.ink|https://www.string.ink/v1|gpt-6.2-sol
aggregator|FennoAI|https://api.fenno.ai||https://api.fenno.ai|https://api.fenno.ai|gpt-6.2-sol
aggregator|RunAPI|https://runapi.site||https://runapi.site|https://runapi.site/v1|gpt-6.2-sol
aggregator|ModelGo|https://modelgo.ai||https://api.modelgo.ai|https://api.modelgo.ai/v1|gpt-6.2-sol
aggregator|OpenModel|https://www.openmodel.ai||https://api.openmodel.ai|https://api.openmodel.ai/v1|gpt-6.2-sol
aggregator|GrooRoute Pro|https://grooroute.pro||https://grooroute.pro|https://grooroute.pro/v1|gpt-6.2-sol
aggregator|BuyToken|https://buytoken.work||https://api.buytoken.work|https://api.buytoken.work/v1|gpt-6.2-sol
aggregator|TokenFactory|https://console.tokenfactory.cn/login||https://api.tokenfactory.cn/anthropic|https://api.tokenfactory.cn/v1|glm-5.3
aggregator|FluxA Token Plan|https://agentmarket.fluxapay.xyz/marketplace/tokenplans||https://api.baiduqianfan.ai/anthropic/tokenplan/team|https://api.baiduqianfan.ai/v2/tokenplan/team|deepseek-v4.1-flash
third_party|SudoCode.chat|https://sudocode.chat||https://api.sudocode.chat|https://api.sudocode.chat/v1|gpt-6.2-sol
third_party|SudoCode.us|https://sudocode.us||https://sudocode.us|https://sudocode.us/v1|gpt-6.2-sol
third_party|AIGoCode|https://aigocode.net||https://api.aigocode.dev|https://api.aigocode.dev|gpt-6.2-sol
aggregator|Qiniu|https://www.qiniu.com||https://api.qnaigc.com|https://api.qnaigc.com/bypass/openai/v1|gpt-6.2-sol
third_party|AICoding|https://aicoding.inc||https://api.aicoding.inc|https://api.aicoding.inc|gpt-6.2-sol
aggregator|SubRouter|https://subrouter.ai||https://subrouter.ai|https://subrouter.ai/v1|gpt-6.2-sol
aggregator|OspreyAI|https://open.ospreyai.cn||https://open.ospreyai.cn|https://open.ospreyai.cn/v1|gpt-6.2-sol
aggregator|Shengsuanyun|https://www.shengsuanyun.com/||https://router.shengsuanyun.com/api|https://router.shengsuanyun.com/api/v1|openai/gpt-6.2-sol
aggregator|88API|https://88api.net||https://api.88api.net|https://api.88api.net/v1|gpt-6.2-sol
third_party|APIKEY.FUN|https://apikey.fan||https://api.apikey.fan|https://api.apikey.fan/v1|gpt-6.2-sol
aggregator|9527CODE|https://9527code.fun||https://9527code.fun|https://9527code.fun/v1|gpt-6.2-sol
aggregator|ClaudeAPI|https://www.apito.ai||https://gw.apito.ai||
aggregator|Code0|https://code0.ai||https://code0.ai|https://code0.ai/v1|gpt-6.2-sol
aggregator|TeamoRouter|https://teamorouter.com||https://api.teamorouter.com|https://api.teamorouter.com/v1|gpt-6.2-sol
aggregator|PPIO|https://ppio.com||https://api.ppio.com/anthropic|https://api.ppio.com/openai/v1|deepseek/deepseek-v4.1-flash
third_party|ClaudeCN|https://claudecn.top||https://claudecn.top|https://claudecn.top/v1|gpt-6.2-sol
aggregator|SiliconFlow|https://cloud.siliconflow.cn/account/ak|https://cloud.siliconflow.cn/models|https://api.siliconflow.cn|https://api.siliconflow.cn/v1|deepseek-ai/DeepSeek-V4-Flash
aggregator|SiliconFlow en|https://cloud.siliconflow.com/account/ak|https://cloud.siliconflow.com/models|https://api.siliconflow.com|https://api.siliconflow.com/v1|MiniMaxAI/MiniMax-M3
aggregator|A6API|https://www.a6api.vip||https://api.a6api.vip|https://api.a6api.vip/v1|gpt-6.2-sol
aggregator|Compshare|https://www.compshare.cn||https://api.modelverse.cn|https://api.modelverse.cn/v1|gpt-6.2-sol
aggregator|Compshare Coding Plan|https://www.compshare.cn||https://cp.compshare.cn|https://cp.compshare.cn/v1|gpt-6.2-sol
aggregator|CCSub|https://www.ccsub.net||https://www.ccsub.net|https://www.ccsub.net/v1|gpt-6.2-sol
third_party|SSSAiCode|https://sssaicodeapi.com||https://node-hk.sssaicodeapi.com/api|https://node-hk.sssaicodeapi.com/api/v1|gpt-6.2-sol
aggregator|SoleAPI|https://soleapi.com||https://soleapi.com|https://soleapi.com/v1|gpt-6.2-sol
third_party|Micu|https://www.micuapi.ai||https://www.micuapi.ai|https://www.micuapi.ai/v1|gpt-6.2-sol
third_party|RightCode|https://www.rightapi.ai||https://www.rightapi.ai/claude|https://www.rightapi.ai/codex/v1|gpt-6.2-sol
third_party|Cubence|https://cubence.com||https://api.cubence.com|https://api.cubence.com/v1|gpt-6.2-sol
third_party|CrazyRouter|https://www.crazyrouter.com||https://cn.crazyrouter.com|https://cn.crazyrouter.com/v1|gpt-6.2-sol
aggregator|DMXAPI|https://www.dmxapi.cn||https://www.dmxapi.cn|https://www.dmxapi.cn/v1|gpt-6.2-sol
aggregator|XycAi|https://xycai.us||https://apicdn.xycai.us|https://apicdn.xycai.us/v1|gpt-6.2-sol
aggregator|AllTokens|https://alltokens.cc||https://alltokens.cc|https://alltokens.cc/v1|gpt-6.2-sol
aggregator|AllTokens SI|https://alltokens.si||https://alltokens.si|https://alltokens.si/v1|gpt-6.2-sol
aggregator|APIONE|https://apione.ai||https://api.apione.ai|https://api.apione.ai/v1|gpt-6.2-sol
aggregator|FastAIToken|https://www.fastaitoken.com||https://www.fastaitoken.com|https://www.fastaitoken.com/v1|gpt-6.2-sol
aggregator|Tu-zi|https://api.tu-zi.com/token||https://api.tu-zi.com|https://api.tu-zi.com/v1|gpt-6.2-sol
aggregator|Amux|https://amux.ai||https://api.amux.ai|https://api.amux.ai/v1|gpt-6.2-sol
aggregator|AtlasCloud|https://www.atlascloud.ai/console/coding-plan||https://api.atlascloud.ai|https://api.atlascloud.ai/v1|zai-org/glm-5.3
aggregator|Soshow|https://aimarket.so-show.com/workbench/access-key||https://maas.so-show.com|https://maas.so-show.com/v1|gpt-6.2-sol
third_party|OpenCode Go|https://opencode.ai/go||https://opencode.ai/zen/go|https://opencode.ai/zen/go/v1|glm-5.3
aggregator|OpenCode Zen|https://opencode.ai/auth||https://opencode.ai/zen|https://opencode.ai/zen/v1|gpt-6.2-sol
aggregator|ModelScope|https://modelscope.cn|https://modelscope.cn/models|https://api-inference.modelscope.cn|https://api-inference.modelscope.cn/v1|ZhipuAI/GLM-5.2
aggregator|AiHubMix|https://aihubmix.com||https://aihubmix.com|https://aihubmix.com/v1|gpt-6.2-sol
aggregator|CherryIN|https://open.cherryin.ai/console/token||https://open.cherryin.net|https://open.cherryin.net/v1|openai/gpt-6.2-sol
third_party|RelaxyCode|https://www.relaxycode.com||https://www.relaxycode.com|https://www.relaxycode.com/v1|gpt-6.2-sol
third_party|E-FlowCode|https://e-flowcode.cc||https://e-flowcode.cc|https://e-flowcode.cc/v1|gpt-6.2-sol
aggregator|OpenRouter|https://openrouter.ai/settings/keys|https://openrouter.ai/models|https://openrouter.ai/api|https://openrouter.ai/api/v1|openai/gpt-6.2-sol
aggregator|TheRouter|https://therouter.ai||https://api.therouter.ai|https://api.therouter.ai/v1|openai/gpt-6.2-sol
aggregator|Baseten|https://app.baseten.co/settings/api_keys||https://inference.baseten.co|https://inference.baseten.co/v1|zai-org/GLM-5.3
aggregator|Novita AI|https://novita.ai||https://api.novita.ai/anthropic|https://api.novita.ai/openai/v1|zai-org/glm-5.3
aggregator|DeepInfra|https://deepinfra.com/dash/api_keys|https://deepinfra.com/models|https://api.deepinfra.com/anthropic|https://api.deepinfra.com/v1|deepseek-ai/DeepSeek-V4.1-Flash-1017
aggregator|Vercel AI Gateway|https://vercel.com/ai-gateway|https://vercel.com/ai-gateway/models|https://ai-gateway.vercel.sh/claude-code|https://ai-gateway.vercel.sh/codex/v1|openai/gpt-6.2-sol
aggregator|Vercel Token Pass|https://vercel.com/docs/ai-gateway/token-pass||https://ai-gateway.vercel.sh/claude-code|https://ai-gateway.vercel.sh/codex/v1|zai/glm-5.3
aggregator|Nebius Token Factory|https://tokenfactory.nebius.com/project/api-keys||https://api.tokenfactory.nebius.com|https://api.tokenfactory.nebius.com/v1|zai-org/GLM-5.3
third_party|ClinePass|https://docs.cline.bot/getting-started/clinepass||https://api.cline.bot/api/v1|https://api.cline.bot/api/v1|cline-pass/kimi-k3.1-pro
aggregator|Groq|https://console.groq.com/keys|https://console.groq.com/docs/models|https://api.groq.com/openai/v1|https://api.groq.com/openai/v1|openai/gpt-oss-120b
aggregator|Hugging Face|https://huggingface.co/inference/models|https://huggingface.co/inference/models|https://router.huggingface.co|https://router.huggingface.co/v1|zai-org/GLM-5.3:baseten
aggregator|Nvidia|https://build.nvidia.com/settings/api-keys|https://build.nvidia.com/models|https://integrate.api.nvidia.com|https://integrate.api.nvidia.com/v1|moonshotai/kimi-k2.6
aggregator|PIPELLM|https://code.pipellm.ai||https://cc-api.pipellm.ai|https://cc-api.pipellm.ai/v1|gpt-6.2-sol
aggregator|JieKou AI|https://jiekou.ai/settings/key-management||https://api.jiekou.ai/anthropic|https://api.jiekou.ai/openai/v1|claude-fable-5-1
aggregator|AICodeWith|https://aicodewith.ai||https://api.aicodewith.ai|https://api.aicodewith.ai/v1|gpt-6.2-sol
third_party|Command Code|https://commandcode.ai/settings/keys||https://api.commandcode.ai/provider|https://api.commandcode.ai/provider/v1|deepseek/deepseek-v4.1-flash
third_party|OpenKodo|https://openkodo.ai/dashboard/keys||https://api.openkodo.ai|https://api.openkodo.ai/v1|deepseek-v4.1-flash-1214
third_party|OpenDesign|https://open-design.ai/cloud/api-keys||https://amr-link.open-design.ai|https://amr-link.open-design.ai/v1|deepseek-v4.1-flash
aggregator|模力方舟|https://moark.com/dashboard/tokens||https://moark.com/anthropic|https://moark.com/v1|deepseek-v4.1-flash
aggregator|SoruxGPT|https://ai.soruxgpt.com/console/token||https://ai.soruxgpt.com|https://ai.soruxgpt.com/v1|gpt-6.2-sol
aggregator|SoruxGPT Coding Plan|https://app.soruxgpt.com||https://app.soruxgpt.com/api/cc|https://app.soruxgpt.com/api/codex|gpt-6.2-sol
aggregator|IKunCode|https://api.ikuncode.ai/console/token||https://api.ikuncode.ai|https://api.ikuncode.ai/v1|gpt-6.2-sol
aggregator|RunToken|https://www.runtoken.ai/console/token||https://www.runtoken.ai|https://www.runtoken.ai/v1|gpt-6.2-sol
aggregator|BotCF|https://botcf.com/console/token||https://botcf.com|https://botcf.com/v1|gpt-6.2-sol
aggregator|YYLX|https://app.yylx.io/keys||https://app.yylx.io|https://app.yylx.io/v1|gpt-6.2-sol
aggregator|TokenFlux|https://tokenflux.com/keys||https://tokenflux.com|https://tokenflux.com/v1|gpt-6.2-sol
aggregator|NekoCode|https://nekoapi.ai/token||https://nekoapi.ai|https://nekoapi.ai/v1|gpt-6.2-sol
aggregator|AIComing|https://aicoming.top||https://api.aicoming.top|https://api.aicoming.top/v1|gpt-6.2-sol
aggregator|Genesis|https://genesis.moi.matrixorigin.cn/taas/||https://token.moi.matrixorigin.cn|https://token.moi.matrixorigin.cn/v1|kimi-k3
aggregator|TeamoRouter Claude|https://teamorouter.com||||
aggregator|Together AI|https://api.together.ai/settings/api-keys|https://www.together.ai/models|||
npm|南京大学|https://repo.nju.edu.cn/npm/
npm|重庆大学|https://mirrors.cqu.edu.cn/npm/
pypi|清华大学|https://mirrors.tuna.tsinghua.edu.cn/pypi/web/simple/
pypi|北京外国语大学|https://mirrors.bfsu.edu.cn/pypi/web/simple/
scoop|南京大学|https://mirror.nju.edu.cn/git/scoop/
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

assets=$(cat <<'ASSETS'
pi|darwin-arm64|v1.10.0|49|https://github.com/earendil-works/pi/releases/download/v1.10.0/pi-darwin-arm64.tar.gz|f62b267c3f5a47b5cf2c560f883b599f530be1729e5a33b4df4769e9b32b1f8f|https://ghproxy.net/https://github.com/earendil-works/pi/releases/download/v1.10.0/pi-darwin-arm64.tar.gz,https://gh-proxy.com/https://github.com/earendil-works/pi/releases/download/v1.10.0/pi-darwin-arm64.tar.gz|
pi|darwin-x64|v1.10.0|51|https://github.com/earendil-works/pi/releases/download/v1.10.0/pi-darwin-x64.tar.gz|ef00212bb6347f81c9c0ab1fde4d07ba958ffb26078e07e6c6202ab1907fe4e6|https://ghproxy.net/https://github.com/earendil-works/pi/releases/download/v1.10.0/pi-darwin-x64.tar.gz,https://gh-proxy.com/https://github.com/earendil-works/pi/releases/download/v1.10.0/pi-darwin-x64.tar.gz|
pi|linux-arm64|v1.10.0|59|https://github.com/earendil-works/pi/releases/download/v1.10.0/pi-linux-arm64.tar.gz|8a481b3a167f8442813e2263b1f6025a99480ac39b1d02f841b4627a8b2aaaba|https://ghproxy.net/https://github.com/earendil-works/pi/releases/download/v1.10.0/pi-linux-arm64.tar.gz,https://gh-proxy.com/https://github.com/earendil-works/pi/releases/download/v1.10.0/pi-linux-arm64.tar.gz|
pi|linux-x64|v1.10.0|60|https://github.com/earendil-works/pi/releases/download/v1.10.0/pi-linux-x64.tar.gz|9d3ab63c88f9974b74526b206592f50b2ef6e5858a5016d174a0234b28a6bd82|https://ghproxy.net/https://github.com/earendil-works/pi/releases/download/v1.10.0/pi-linux-x64.tar.gz,https://gh-proxy.com/https://github.com/earendil-works/pi/releases/download/v1.10.0/pi-linux-x64.tar.gz|
omp|darwin-arm64|v19.8.6|308|https://github.com/can1357/oh-my-pi/releases/download/v19.8.6/omp-darwin-arm64|de4fa2003e334dcf82eaef09349a62117fb0d822e4d280b785dfa7560f52e26f|https://ghproxy.net/https://github.com/can1357/oh-my-pi/releases/download/v19.8.6/omp-darwin-arm64,https://gh-proxy.com/https://github.com/can1357/oh-my-pi/releases/download/v19.8.6/omp-darwin-arm64|
omp|darwin-x64|v19.8.6|322|https://github.com/can1357/oh-my-pi/releases/download/v19.8.6/omp-darwin-x64|cd9315fb929cfd2028ce9e1538c92184465e6e3fe5ab3b2b8e8ea944f9bc658e|https://ghproxy.net/https://github.com/can1357/oh-my-pi/releases/download/v19.8.6/omp-darwin-x64,https://gh-proxy.com/https://github.com/can1357/oh-my-pi/releases/download/v19.8.6/omp-darwin-x64|
omp|linux-arm64|v19.8.6|329|https://github.com/can1357/oh-my-pi/releases/download/v19.8.6/omp-linux-arm64|f10129bb10f23627e532d045ea83163c5e6d02ed6d9c2579377f43488cc2f1db|https://ghproxy.net/https://github.com/can1357/oh-my-pi/releases/download/v19.8.6/omp-linux-arm64,https://gh-proxy.com/https://github.com/can1357/oh-my-pi/releases/download/v19.8.6/omp-linux-arm64|
omp|linux-x64|v19.8.6|332|https://github.com/can1357/oh-my-pi/releases/download/v19.8.6/omp-linux-x64|db61442cb892ff15771242432255121a56adc16f8204dbe0f4fd8dc042e36d14|https://ghproxy.net/https://github.com/can1357/oh-my-pi/releases/download/v19.8.6/omp-linux-x64,https://gh-proxy.com/https://github.com/can1357/oh-my-pi/releases/download/v19.8.6/omp-linux-x64|
dsh|darwin-arm64|0.3.0rc2|96|https://files.pythonhosted.org/packages/1d/6e/e0d1f82df04b39c37602639ce1bac535ac50af85ad170ebc958a3a99aaeb/deepseek_harness_runtime_bin-0.3.0rc2-py3-none-macosx_14_0_arm64.whl|cbfe724a8e6a7a1e8b414cd9e92581e6b0810669642677f08cfaf698b8708bbd|https://mirrors.tuna.tsinghua.edu.cn/pypi/web/packages/1d/6e/e0d1f82df04b39c37602639ce1bac535ac50af85ad170ebc958a3a99aaeb/deepseek_harness_runtime_bin-0.3.0rc2-py3-none-macosx_14_0_arm64.whl,https://mirrors.bfsu.edu.cn/pypi/web/packages/1d/6e/e0d1f82df04b39c37602639ce1bac535ac50af85ad170ebc958a3a99aaeb/deepseek_harness_runtime_bin-0.3.0rc2-py3-none-macosx_14_0_arm64.whl,https://files.pythonhosted.org/packages/1d/6e/e0d1f82df04b39c37602639ce1bac535ac50af85ad170ebc958a3a99aaeb/deepseek_harness_runtime_bin-0.3.0rc2-py3-none-macosx_14_0_arm64.whl|
dsh|darwin-x64|0.3.0rc2|100|https://files.pythonhosted.org/packages/9d/cb/d216240164ebf6cdfd89f8439c10f8e2520eadd86f947e30baaba08cc347/deepseek_harness_runtime_bin-0.3.0rc2-py3-none-macosx_14_0_x86_64.whl|2f37eb8bbefbf6a79a3ddbe40eb0304b800b4490125d149f96c8952a8d50bd78|https://mirrors.tuna.tsinghua.edu.cn/pypi/web/packages/9d/cb/d216240164ebf6cdfd89f8439c10f8e2520eadd86f947e30baaba08cc347/deepseek_harness_runtime_bin-0.3.0rc2-py3-none-macosx_14_0_x86_64.whl,https://mirrors.bfsu.edu.cn/pypi/web/packages/9d/cb/d216240164ebf6cdfd89f8439c10f8e2520eadd86f947e30baaba08cc347/deepseek_harness_runtime_bin-0.3.0rc2-py3-none-macosx_14_0_x86_64.whl,https://files.pythonhosted.org/packages/9d/cb/d216240164ebf6cdfd89f8439c10f8e2520eadd86f947e30baaba08cc347/deepseek_harness_runtime_bin-0.3.0rc2-py3-none-macosx_14_0_x86_64.whl|
dsh|linux-arm64|0.3.0rc2|104|https://files.pythonhosted.org/packages/00/31/da1da50dc43c6935ce659be36f25bdb8839db622559ac8abe1e95bf4ff5e/deepseek_harness_runtime_bin-0.3.0rc2-py3-none-manylinux_2_28_aarch64.whl|b6225ac93026a9ca7099cf0b16a14334d1204f22bf60c51b7424cf880d118361|https://mirrors.tuna.tsinghua.edu.cn/pypi/web/packages/00/31/da1da50dc43c6935ce659be36f25bdb8839db622559ac8abe1e95bf4ff5e/deepseek_harness_runtime_bin-0.3.0rc2-py3-none-manylinux_2_28_aarch64.whl,https://mirrors.bfsu.edu.cn/pypi/web/packages/00/31/da1da50dc43c6935ce659be36f25bdb8839db622559ac8abe1e95bf4ff5e/deepseek_harness_runtime_bin-0.3.0rc2-py3-none-manylinux_2_28_aarch64.whl,https://files.pythonhosted.org/packages/00/31/da1da50dc43c6935ce659be36f25bdb8839db622559ac8abe1e95bf4ff5e/deepseek_harness_runtime_bin-0.3.0rc2-py3-none-manylinux_2_28_aarch64.whl|
dsh|linux-x64|0.3.0rc2|102|https://files.pythonhosted.org/packages/d7/8d/034bc821889eb3e968c095313e6328450337c910391fef5f91fcd2e13e57/deepseek_harness_runtime_bin-0.3.0rc2-py3-none-manylinux_2_28_x86_64.whl|3f51e90feff92d57b19ddc9a4efbd353c03fef077c4541cc7a6f51ae2c9d44a6|https://mirrors.tuna.tsinghua.edu.cn/pypi/web/packages/d7/8d/034bc821889eb3e968c095313e6328450337c910391fef5f91fcd2e13e57/deepseek_harness_runtime_bin-0.3.0rc2-py3-none-manylinux_2_28_x86_64.whl,https://mirrors.bfsu.edu.cn/pypi/web/packages/d7/8d/034bc821889eb3e968c095313e6328450337c910391fef5f91fcd2e13e57/deepseek_harness_runtime_bin-0.3.0rc2-py3-none-manylinux_2_28_x86_64.whl,https://files.pythonhosted.org/packages/d7/8d/034bc821889eb3e968c095313e6328450337c910391fef5f91fcd2e13e57/deepseek_harness_runtime_bin-0.3.0rc2-py3-none-manylinux_2_28_x86_64.whl|
switch|darwin-arm64|v5.13.0|9|https://github.com/SaladDay/cc-switch-cli/releases/download/v5.13.0/cc-switch-cli-darwin-arm64.tar.gz|80015d13235587ff8817848ba744dde716d73bc624debed8ee028eb1307fe91f|https://ghproxy.net/https://github.com/SaladDay/cc-switch-cli/releases/download/v5.13.0/cc-switch-cli-darwin-arm64.tar.gz,https://gh-proxy.com/https://github.com/SaladDay/cc-switch-cli/releases/download/v5.13.0/cc-switch-cli-darwin-arm64.tar.gz|
switch|darwin-x64|v5.13.0|10|https://github.com/SaladDay/cc-switch-cli/releases/download/v5.13.0/cc-switch-cli-darwin-x64.tar.gz|1c8ff8b8337fbed27f57e7a20bdc26be3b0bfa6e8837854f147641dfa8dd93e8|https://ghproxy.net/https://github.com/SaladDay/cc-switch-cli/releases/download/v5.13.0/cc-switch-cli-darwin-x64.tar.gz,https://gh-proxy.com/https://github.com/SaladDay/cc-switch-cli/releases/download/v5.13.0/cc-switch-cli-darwin-x64.tar.gz|
switch|linux-arm64|v5.13.0|9|https://github.com/SaladDay/cc-switch-cli/releases/download/v5.13.0/cc-switch-cli-linux-arm64-musl.tar.gz|56ba6479c66078685d1cb23ac10c71fe44141c02cf84083fb0d0bd1ab5079e35|https://ghproxy.net/https://github.com/SaladDay/cc-switch-cli/releases/download/v5.13.0/cc-switch-cli-linux-arm64-musl.tar.gz,https://gh-proxy.com/https://github.com/SaladDay/cc-switch-cli/releases/download/v5.13.0/cc-switch-cli-linux-arm64-musl.tar.gz|
switch|linux-x64|v5.13.0|10|https://github.com/SaladDay/cc-switch-cli/releases/download/v5.13.0/cc-switch-cli-linux-x64-musl.tar.gz|ab7445fd71fff0f61a52356e87f198d5f1aaab6da6dd28eaf9cc7f68118bcf71|https://ghproxy.net/https://github.com/SaladDay/cc-switch-cli/releases/download/v5.13.0/cc-switch-cli-linux-x64-musl.tar.gz,https://gh-proxy.com/https://github.com/SaladDay/cc-switch-cli/releases/download/v5.13.0/cc-switch-cli-linux-x64-musl.tar.gz|
codex|linux-x64|rust-v0.179.0|198|https://registry.npmjs.org/@openai/codex/-/codex-0.179.0-linux-x64.tgz|e3edec707b872f22e4c2f7ae20489f4ef05e349abe3fae98d52fdefdbe83849d3b7a0a1bb34ca37cba83b7878b82b287a868e364e6463c2ec3e84c6519604ca8|https://registry.npmmirror.com/@openai/codex/-/codex-0.179.0-linux-x64.tgz,https://repo.nju.edu.cn/npm/@openai/codex/-/codex-0.179.0-linux-x64.tgz,https://registry.npmjs.org/@openai/codex/-/codex-0.179.0-linux-x64.tgz|415bdd1152999b6d54c36986fb8f0b6fcf0ed6dfd1fdeab6f3137273cf1eb3cf
claude|linux-x64|2.1.353|180|https://registry.npmjs.org/@anthropic-ai/claude-code-linux-x64/-/claude-code-linux-x64-2.1.353.tgz|2cb56b6e8e49e03e3fffa23b7488230728966b5d5c2934b852b8fad4bc84e39e0f47ca1ae239e9f719835ea4e2859f6a77ab6f1a155ac701ef501b0cda1b6a72|https://registry.npmmirror.com/@anthropic-ai/claude-code-linux-x64/-/claude-code-linux-x64-2.1.353.tgz,https://repo.nju.edu.cn/npm/@anthropic-ai/claude-code-linux-x64/-/claude-code-linux-x64-2.1.353.tgz,https://registry.npmjs.org/@anthropic-ai/claude-code-linux-x64/-/claude-code-linux-x64-2.1.353.tgz|
node|linux-x64|v24.24.0|40|https://nodejs.org/dist/v24.24.0/node-v24.24.0-linux-x64.tar.gz|dde10a3a9dc4b3a942ecd0aef322dd9ed3ad869eebe7988cfba8101efd6ea937|https://cdn.npmmirror.com/binaries/node/v24.24.0/node-v24.24.0-linux-x64.tar.gz,https://mirrors.tuna.tsinghua.edu.cn/nodejs-release/v24.24.0/node-v24.24.0-linux-x64.tar.gz,https://nodejs.org/dist/v24.24.0/node-v24.24.0-linux-x64.tar.gz|
llama|linux-x64|b13559|25|https://github.com/ggml-org/llama.cpp/releases/download/b13559/llama-b13559-bin-ubuntu-x64.tar.gz|d631ae492143ce7c059d2625c33a729a91aa22a75b2c14392dee2ccea6b79ecb|https://gh-proxy.com/https://github.com/ggml-org/llama.cpp/releases/download/b13559/llama-b13559-bin-ubuntu-x64.tar.gz,https://ghproxy.net/https://github.com/ggml-org/llama.cpp/releases/download/b13559/llama-b13559-bin-ubuntu-x64.tar.gz|
codex|linux-arm64|rust-v0.179.0|200|https://registry.npmjs.org/@openai/codex/-/codex-0.179.0-linux-arm64.tgz|942f2bbbbf41aac338e4c812e460fba1160ab9c469ecaacaad23e493d58c79c3993c9d8cf4741cfd10079fb92e8ef7af4b9503406d5df9e04013102f2fd8d3ce|https://registry.npmmirror.com/@openai/codex/-/codex-0.179.0-linux-arm64.tgz,https://repo.nju.edu.cn/npm/@openai/codex/-/codex-0.179.0-linux-arm64.tgz,https://registry.npmjs.org/@openai/codex/-/codex-0.179.0-linux-arm64.tgz|2e03124a73bd05e332fca1d82beccdcdc05890ec3629fba919aa4044bec7d179
claude|linux-arm64|2.1.353|180|https://registry.npmjs.org/@anthropic-ai/claude-code-linux-arm64/-/claude-code-linux-arm64-2.1.353.tgz|88c792e0d4dd8cdca9a2a31447e9bfb6b23bd90155685b4dc4a3ba5ac38792c0d4dcaf982cd05cef9f40dddc62cf9a9f200c6ca651257f396a31073e194eea9d|https://registry.npmmirror.com/@anthropic-ai/claude-code-linux-arm64/-/claude-code-linux-arm64-2.1.353.tgz,https://repo.nju.edu.cn/npm/@anthropic-ai/claude-code-linux-arm64/-/claude-code-linux-arm64-2.1.353.tgz,https://registry.npmjs.org/@anthropic-ai/claude-code-linux-arm64/-/claude-code-linux-arm64-2.1.353.tgz|
node|linux-arm64|v24.24.0|40|https://nodejs.org/dist/v24.24.0/node-v24.24.0-linux-arm64.tar.gz|b6f6681e3560e4d61ffbcd6686e25640624276f4b6b28015647bbeee0fb9a5a8|https://cdn.npmmirror.com/binaries/node/v24.24.0/node-v24.24.0-linux-arm64.tar.gz,https://mirrors.tuna.tsinghua.edu.cn/nodejs-release/v24.24.0/node-v24.24.0-linux-arm64.tar.gz,https://nodejs.org/dist/v24.24.0/node-v24.24.0-linux-arm64.tar.gz|
llama|linux-arm64|b13559|21|https://github.com/ggml-org/llama.cpp/releases/download/b13559/llama-b13559-bin-ubuntu-arm64.tar.gz|26f4b72cd67496696aa20777aa7920829bc33f42b44e5841a2d013d00f2e9500|https://gh-proxy.com/https://github.com/ggml-org/llama.cpp/releases/download/b13559/llama-b13559-bin-ubuntu-arm64.tar.gz,https://ghproxy.net/https://github.com/ggml-org/llama.cpp/releases/download/b13559/llama-b13559-bin-ubuntu-arm64.tar.gz|
codex|darwin-x64|rust-v0.179.0|191|https://registry.npmjs.org/@openai/codex/-/codex-0.179.0-darwin-x64.tgz|93451c379f9835c383eccb1148ff2686129189df36feb46bb08460126c51bf6ae6ea97a4eeb3905457bbbb05b208ba503d0b7e1f6c69282faed686121da35291|https://registry.npmmirror.com/@openai/codex/-/codex-0.179.0-darwin-x64.tgz,https://repo.nju.edu.cn/npm/@openai/codex/-/codex-0.179.0-darwin-x64.tgz,https://registry.npmjs.org/@openai/codex/-/codex-0.179.0-darwin-x64.tgz|5010d99ff76640592280ef1a9af4b784ea7dd035baddca03894bc32892c03f61
claude|darwin-x64|2.1.353|180|https://registry.npmjs.org/@anthropic-ai/claude-code-darwin-x64/-/claude-code-darwin-x64-2.1.353.tgz|c7de6dc1664b8190f725b9c3e190ab7aeb191a307a5f73cf536d23f4b3390053de7b304e729e4cbf52414a3f9196b264822b2f9f2843b0ceb7284d2620c87327|https://registry.npmmirror.com/@anthropic-ai/claude-code-darwin-x64/-/claude-code-darwin-x64-2.1.353.tgz,https://repo.nju.edu.cn/npm/@anthropic-ai/claude-code-darwin-x64/-/claude-code-darwin-x64-2.1.353.tgz,https://registry.npmjs.org/@anthropic-ai/claude-code-darwin-x64/-/claude-code-darwin-x64-2.1.353.tgz|
node|darwin-x64|v24.24.0|40|https://nodejs.org/dist/v24.24.0/node-v24.24.0-darwin-x64.tar.gz|584e8ea7a28ae61bd74d550c23883026b6febf7c0def35588a0ff62128875272|https://cdn.npmmirror.com/binaries/node/v24.24.0/node-v24.24.0-darwin-x64.tar.gz,https://mirrors.tuna.tsinghua.edu.cn/nodejs-release/v24.24.0/node-v24.24.0-darwin-x64.tar.gz,https://nodejs.org/dist/v24.24.0/node-v24.24.0-darwin-x64.tar.gz|
codex|darwin-arm64|rust-v0.179.0|176|https://registry.npmjs.org/@openai/codex/-/codex-0.179.0-darwin-arm64.tgz|24eccc6bfb92c02d471f8aa7c8db5617d32be5cc23175644c82f8995a8488dad77681c3c2b5ac429d48985849475d1b66a9ad4c256883c702d8ecf104908e732|https://registry.npmmirror.com/@openai/codex/-/codex-0.179.0-darwin-arm64.tgz,https://repo.nju.edu.cn/npm/@openai/codex/-/codex-0.179.0-darwin-arm64.tgz,https://registry.npmjs.org/@openai/codex/-/codex-0.179.0-darwin-arm64.tgz|f5ddaf7d46079c0129c96a7f338aaa45720dc01ff0c27354c211e7beeecc9333
claude|darwin-arm64|2.1.353|180|https://registry.npmjs.org/@anthropic-ai/claude-code-darwin-arm64/-/claude-code-darwin-arm64-2.1.353.tgz|a39bf37fd54a8303c697933797d385a20cf6e8023fc68f9b2fe8e37385b18b3233db0cbf8062288d3dde6b59d7dd46860caf5acb9525d46d292a127bf35784d6|https://registry.npmmirror.com/@anthropic-ai/claude-code-darwin-arm64/-/claude-code-darwin-arm64-2.1.353.tgz,https://repo.nju.edu.cn/npm/@anthropic-ai/claude-code-darwin-arm64/-/claude-code-darwin-arm64-2.1.353.tgz,https://registry.npmjs.org/@anthropic-ai/claude-code-darwin-arm64/-/claude-code-darwin-arm64-2.1.353.tgz|
node|darwin-arm64|v24.24.0|40|https://nodejs.org/dist/v24.24.0/node-v24.24.0-darwin-arm64.tar.gz|a729e07b7a04780eaf657544ab0a6d6c25a64a06f835cbc4caf50d9fe4126e14|https://cdn.npmmirror.com/binaries/node/v24.24.0/node-v24.24.0-darwin-arm64.tar.gz,https://mirrors.tuna.tsinghua.edu.cn/nodejs-release/v24.24.0/node-v24.24.0-darwin-arm64.tar.gz,https://nodejs.org/dist/v24.24.0/node-v24.24.0-darwin-arm64.tar.gz|
llama|darwin-arm64|b13559|18|https://github.com/ggml-org/llama.cpp/releases/download/b13559/llama-b13559-bin-macos-arm64.tar.gz|59fdff6b7407771bbeb3cfe7122fcb908193905ff8b2046467a87391c9f19d44|https://gh-proxy.com/https://github.com/ggml-org/llama.cpp/releases/download/b13559/llama-b13559-bin-macos-arm64.tar.gz,https://ghproxy.net/https://github.com/ggml-org/llama.cpp/releases/download/b13559/llama-b13559-bin-macos-arm64.tar.gz|
qwen|all|3-0.6B-Q8_0|640|https://huggingface.co/Qwen/Qwen3-0.6B-GGUF/resolve/23749fefcc72300e3a2ad315e1317431b06b590a/Qwen3-0.6B-Q8_0.gguf|9465e63a22add5354d9bb4b99e90117043c7124007664907259bd16d043bb031|https://modelscope.cn/models/Qwen/Qwen3-0.6B-GGUF/resolve/master/Qwen3-0.6B-Q8_0.gguf,https://hf-mirror.com/Qwen/Qwen3-0.6B-GGUF/resolve/23749fefcc72300e3a2ad315e1317431b06b590a/Qwen3-0.6B-Q8_0.gguf,https://huggingface.co/Qwen/Qwen3-0.6B-GGUF/resolve/23749fefcc72300e3a2ad315e1317431b06b590a/Qwen3-0.6B-Q8_0.gguf|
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
    local base="${STARTAI_MIRROR:-}" source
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

module_local() {
    echo '  本地对话  /  Qwen3 0.6B · 轻量问答，建议至少 4 GB 内存'
    echo '  使用 llama.cpp 在本机推理，不启动网络服务。输入 /exit 返回。'
    if [[ "$STARTAI_MODEL_MIRROR" == 1 ]]; then echo '  模型优先使用 hf-mirror.com，校验值与原站相同。'; fi
    resolve_tools llama qwen || return 0
    local extra=()
    if [[ -n "$1" ]]; then extra=(--temp 0 -p "$1"); fi
    echo '  正在载入模型。看到 > 后输入中文，按回车发送。输入 /exit 返回。' 
    "$tool_llama" -m "$tool_qwen" --offline -c 4096 --reasoning off --no-warmup --simple-io --log-disable --no-show-timings "${extra[@]}" ||
        echo '模型未能正常退出，请检查内存、系统库和模型文件。'
}

module_code() {
    local index name exe cmd title tag summary note
    local choices=() ids=() notes=()
    index=-1
    while IFS='|' read -r cmd title tag summary note; do
        if [[ "$STARTAI_ASSISTANT" == "$cmd" ]]; then index=${#ids[@]}; fi
        ids+=("$cmd")
        choices+=("$title  $tag  $summary")
        notes+=("$note")
    done <<'ASSISTANTS'
codex|Codex CLI|代码审查|适合用 OpenAI 模型读仓库、改代码和运行测试。可以先审阅变更，再决定是否应用。|可用 ChatGPT 账号或 API Key。适合已有 OpenAI 工作流的项目。
claude|Claude Code|跨文件改动|适合用 Claude 梳理大型项目、规划重构并联动修改多个文件。可用 CLAUDE.md 约定项目规则。|使用 Claude 账号或 API。Windows 部分功能需要 Git for Windows。
pi|Pi|精简可扩展|适合自己搭建工作流。基础工具负责读写、编辑和执行命令，模型、技能和扩展由你选择。|计划模式和子代理可通过扩展补充。Windows 执行 Bash 命令需要 Bash 环境。
omp|Oh My Pi|内置协作工具|Pi 的增强分支。内置子代理和代码导航，适合把复杂任务拆开处理，减少手动装扩展的步骤。|独立命令 omp，无需先安装 Pi。Windows x64 约 159 MB，部分功能依赖语言服务器。
dsh|DeepSeek Harness|浏览器工作台|适合在浏览器中使用 DeepSeek、管理会话和插件。启动 dsh web，只监听本机回环地址。|使用候选版运行包，自带 Node 环境。首次在工作台配置服务，终端按 Ctrl+C 停止。
ASSISTANTS
    if [[ -z "$STARTAI_ASSISTANT" ]]; then choose '选择编程助手' "${choices[@]}" || return 0; fi
    if ((index < 0)); then echo '不支持的编程助手。'; return 1; fi
    name="${ids[index]}"
    echo "  ${choices[index]}  ·  $name"
    echo "  ${notes[index]}"
    resolve_tools "$name" || return 0
    case "$name" in
        codex) exe=$tool_codex ;;
        claude) exe=$tool_claude ;;
        pi) exe=$tool_pi ;;
        omp) exe=$tool_omp ;;
        dsh) exe=$tool_dsh ;;
    esac
    if [[ "$name" == dsh ]]; then
        local DSH_HOME="${DSH_HOME:-${XDG_DATA_HOME:-$HOME/.local/share}/startAIonetap/dsh}"
        export DSH_HOME
    fi
    echo "  启动文件  $exe"
    "$exe" --version || { echo '版本检测失败，请检查工具和系统依赖。'; return 1; }
    echo "  工作目录  $PWD"
    echo '  只在可信项目中启动。首次使用请按工具提示登录或设置模型。'
    ask '在此目录启动编程助手？[y/N]'
    if [[ "$answer" == [yY] ]]; then
        if [[ "$name" == dsh ]]; then "$exe" web --host 127.0.0.1 --port 0
        else "$exe"; fi
    fi
}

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
'use strict';
const readline = require('node:readline');
const {Writable} = require('node:stream');
const clean = s => String(s).replace(/[\x00-\x09\x0b-\x1f\x7f-\x9f\u202a-\u202e\u2066-\u2069]/g, '');
function baseURL(value) {
  if (!/^https:\/\/[a-z0-9.-]+\.[a-z]{2,63}(:[0-9]{1,5})?(\/[a-z0-9._~/-]*)?$/i.test(value)) throw Error();
  const u = new URL(value);
  if (u.port === '0' || u.username || u.password) throw Error();
  return u.href.replace(/\/+$/, '');
}

function connection(base, key, transport = fetch) {
  const url = baseURL(base);
  return async (path, body) => {
    try {
      const res = await transport(url + path, {
        method: body ? 'POST' : 'GET', redirect: 'error',
        headers: {'Authorization': 'Bearer ' + key, 'Content-Type': 'application/json'},
        body: body ? JSON.stringify(body) : undefined,
        signal: AbortSignal.timeout(body ? 90000 : 15000)
      });
      if (!res.ok) {
        const hint = {401:'请核对密钥',402:'请检查余额',403:'请检查授权',404:'请核对接口路径或模型',429:'请求过于频繁或配额不足'};
        throw new Error('HTTP ' + res.status + ' · ' + (hint[res.status] || '服务商未接受请求'));
      }
      let size = 0;
      const chunks = [];
      for await (const chunk of res.body) {
        size += chunk.length;
        if (size > 4194304) throw Error();
        chunks.push(chunk);
      }
      return JSON.parse(Buffer.concat(chunks).toString('utf8'));
    } catch (err) {
      throw Error(/^HTTP \d{3} · /.test(err.message) ? err.message : '连接失败、超时、发生重定向或返回格式异常。');
    }
  };
}

async function session(base, ask, write, transport) {
  const endpoint = baseURL(base);
  write('服务商将收到密钥和对话内容，发送消息可能产生费用。');
  write('请核对 API 地址  ' + endpoint);
  if ((await ask('信任此地址并连接？[y/N] ')).trim().toLowerCase() !== 'y') return;
  const key = (await ask('API Key（输入隐藏，仅本次使用） ', true)).trim();
  if (!key || !/^[!-~]+$/.test(key)) return;
  const request = connection(endpoint, key, transport);
  const display = value => write(clean(value).split(key).join('[已隐藏]'));
  let ids = [];
  try {
    const result = await request('/models');
    ids = [...new Set(result.data.map(m => m.id).filter(id =>
      typeof id === 'string' && /^[a-z0-9._:/+-]{1,200}$/i.test(id)))].sort();
    display('已连接，接口返回 ' + ids.length + ' 个模型。可用权限以实际请求为准。');
  } catch (e) {
    display(e.message.startsWith('HTTP ') ? e.message : '无法读取模型列表。');
    if (/^HTTP (401|403) /.test(e.message)) return;
    display('若服务商未提供模型目录，可直接输入模型 ID。');
  }
  let selected = '', pool = ids;
  while (!selected) {
    pool.slice(0,12).forEach((id,i) => display('  '+ (i+1) +'  '+id));
    const choice = (await ask('选编号、输入完整模型 ID 或 /查找词，回车退出 > ')).trim();
    if (!choice) return;
    if (choice.startsWith('/')) {
      pool = ids.filter(id => id.toLowerCase().includes(choice.slice(1).toLowerCase()));
    } else if (/^\d+$/.test(choice)) selected = pool[Number(choice)-1] || '';
    else if (/^[a-z0-9._:/+-]{1,200}$/i.test(choice)) selected = choice;
  }
  display('使用 ' + selected + ' · /clear 清除上下文 · /exit 返回菜单');
  let history = [];
  for (;;) {
    const prompt = (await ask('你 > ')).trim();
    if (!prompt || prompt === '/exit') return;
    if (prompt === '/clear') { history = []; continue; }
    if (prompt.includes(key)) { write('消息含本次密钥，已取消发送。'); continue; }
    const messages = [...history.slice(-12), {role:'user',content:prompt}];
    try {
      const data = await request('/chat/completions', {model:selected, messages, stream:false});
      const answer = data.choices?.[0]?.message?.content;
      if (typeof answer !== 'string' || !answer.trim()) { write('未收到文本回复，请确认接口兼容性。'); continue; }
      const safe = clean(answer).split(key).join('[已隐藏]');
      display('AI > ' + safe);
      history = [...messages,{role:'assistant',content:safe}];
    } catch (e) { display(e.message); }
  }
}

async function main() {
  const {stdin, stdout} = process;
  if (!stdin.isTTY || !stdout.isTTY) { console.error('请在交互终端中使用云端对话。'); return; }
  let secret = false;
  const output = new Writable({write(data, _, done) {
    if (!secret) stdout.write(data);
    done();
  }});
  const rl = readline.createInterface({input:stdin, output, terminal:true, historySize:0});
  rl.once('SIGINT', () => { rl.close(); process.exit(0); });
  const ask = (q, hide=false) => new Promise(resolve => {
    secret = hide;
    if (hide) stdout.write(q);
    rl.question(hide ? '' : q, s => {
      if (hide) stdout.write('\n');
      secret = false;
      resolve(s);
    });
  });
  try { await session(process.argv[2],ask,s=>console.log(s)); }
  finally { rl.close(); }
}
if (require.main === module) main().catch(() => { console.error('连接中止，请检查地址或终端。'); process.exitCode=1; });
module.exports = {baseURL,session};
ENDCLIENT
    "$tool_node" "$temp/client.cjs" "$endpoint"
)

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

module_quick() {
    local index
    echo '  第一步  选择你想完成的事'
    choose '选择路线' '帮我问第一句 · 本机改写群通知，无需账号' '用 AI 帮我写代码 · 比较五款编程助手' '用已有的 API Key 聊天 · 可查询模型' '自由聊天 · 本机' '日常任务示例 · 写作、学习和整理' || return 0
    echo '  第二步  检查已有组件，只补齐缺少的部分'
    case "$index" in
        0) module_ideas hello ;;
        1) module_code ;;
        2) module_cloud ;;
        3) module_local ;;
        4) module_ideas ;;
    esac
}

module_scoop() {
    echo 'Scoop 适用于 Windows。当前平台可通过模块 1、5 和 6 独立安装，模块 8 清理。'
}

module_ideas() {
    local index=-1 id label question follow preset="$1"
    local labels=() questions=() followups=()
    [[ -n "$preset" ]] || preset="$STARTAI_STARTER"
    while IFS='|' read -r id label question follow; do
        if [[ "$id" == "$preset" ]]; then index=${#labels[@]}; fi
        labels+=("$label")
        questions+=("$question")
        followups+=("$follow")
    done <<'STARTERS'
hello|帮我问第一句|请把这句话改成一条礼貌的群通知，保留时间和地点：周五下午三点在二楼会议室开会，记得带笔记本。|改成一句话，语气轻松一点。
thanks|写一条感谢短信|同事小林昨天帮我修好了电脑，请帮我写一条简短、自然的感谢短信。|语气再轻松一点。
plan|整理待办清单|请把这段话整理成一份三项购物清单，每行一项：要买两盒牛奶、六个鸡蛋和三个苹果。|再加上一袋面包。
explain|用大白话学知识|请用小学生听得懂的话解释为什么雨后会出现彩虹，最多三句话。|请再用一个生活中的例子解释。
translate|翻译一封短邮件|请把这句中文翻译成礼貌、自然的英文邮件：谢谢你的邀请，我下周三上午有空，请问在哪里见面？|再给我一个更简短的版本。
trip|准备出门物品|明天有小雨，我要步行去公园野餐。请列出五件最该带的物品，并简短说明理由。|如果改成晴天，需要换掉什么？
STARTERS
    if [[ -z "$preset" ]]; then choose '选一个本机示例' "${labels[@]}" || return 0; fi
    if ((index < 0)); then echo '未找到这个示例。'; return 1; fi
    printf '  %s  ·  本机示范，不调用收费接口\n  将自动提问  %s\n  可以追问  %s\n' "${labels[index]}" "${questions[index]}" "${followups[index]}"
    module_local "${questions[index]}"
}

startup=$STARTAI_RUN # route by id
if [[ -n "$startup" ]]; then
    case "$startup" in
        switch) module_switch ;;
        providers) module_providers ;;
        mirrors) module_mirrors ;;
        local) module_local ;;
        code) module_code ;;
        cloud) module_cloud ;;
        doctor) module_doctor ;;
        manage) module_manage ;;
        quick) module_quick ;;
        scoop) module_scoop ;;
        ideas) module_ideas ;;
        *) echo '未知模块，请检查 STARTAI_RUN。' ;;
    esac
    exit $?
fi
while :; do
    printf '\n  startAIonetap  /  2.6\n'
    [[ "$preview" == 1 ]] && echo '  预览模式 · 不下载、不写配置、不打开浏览器'
    cat <<'MENU'
  1  CC Switch CLI
  2  中转站与模型目录
  3  MirrorZ 永久换源与恢复
  4  本地对话 · 无需密钥
  5  编程助手 · 五款工具对比与安装
  6  云端对话 · 连接兼容 API
  7  环境检查与故障定位
  8  已安装组件与清理
  9  新机向导
  10  Scoop 轻量包管理
  11  日常任务示例
  0  退出
MENU
    ask '输入编号，回车运行 9'
    [[ -n "$answer" ]] || answer=9
    case "$answer" in
        1) module_switch ;;
        2) module_providers ;;
        3) module_mirrors ;;
        4) module_local ;;
        5) module_code ;;
        6) module_cloud ;;
        7) module_doctor ;;
        8) module_manage ;;
        9) module_quick ;;
        10) module_scoop ;;
        11) module_ideas ;;
        0) exit 0 ;;
        *) echo '请输入菜单编号。' ;;
    esac
done
)
