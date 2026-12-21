# startAIonetap | Windows PowerShell 5.1 and PowerShell 7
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
& {
$ErrorActionPreference = 'Stop'
$preview = $env:STARTAI_PREVIEW -eq '1'
$catalog = @'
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
'@ -split '\r?\n'

function Read-Choice([string]$Prompt) {
    $value = Read-Host $Prompt
    if ($null -eq $value) { throw [System.OperationCanceledException]::new() }
    return $value.Trim()
}

function Select-MenuItem($Items, [string]$Prompt) {
    for ($i=0; $i -lt $Items.Count; $i++) {
        Write-Host ("  {0}  {1}" -f ($i+1), $Items[$i])
    }
    Write-Host '  0  返回'
    while ($true) {
        $n = Read-Choice $Prompt
        if ($n -eq '0') { return -1 }
        if ($n -match '^[1-9]\d{0,2}$' -and [int]$n -le $Items.Count) { return ([int]$n - 1) }
        Write-Host '请输入菜单中的编号。' -ForegroundColor Yellow
    }
}

function Open-WebPage([string]$Url) {
    Write-Host "  $Url"
    if (!$preview) {
        try { Start-Process -FilePath $Url }
        catch { Write-Host '无法启动浏览器，请复制上方网址手动打开。' -ForegroundColor Yellow }
    }
}

function Find-Program([string]$Name) {
    $cmd = Get-Command "$Name.cmd","$Name.exe" -CommandType Application -ErrorAction SilentlyContinue | Select-Object -First 1
    if ($cmd) { return $cmd.Source }
}

$assets = @'
pi|win-arm64|v1.10.0|57|https://github.com/earendil-works/pi/releases/download/v1.10.0/pi-windows-arm64.zip|28cd1c08118f53f643067af6f10b035cfa23138613da4356f67543400ed6f527|https://ghproxy.net/https://github.com/earendil-works/pi/releases/download/v1.10.0/pi-windows-arm64.zip,https://gh-proxy.com/https://github.com/earendil-works/pi/releases/download/v1.10.0/pi-windows-arm64.zip|
pi|win-x64|v1.10.0|63|https://github.com/earendil-works/pi/releases/download/v1.10.0/pi-windows-x64.zip|ebfb395df6253aebf410f1efb27c8bc763d126b525f6a6b0adef6b952e5761cb|https://ghproxy.net/https://github.com/earendil-works/pi/releases/download/v1.10.0/pi-windows-x64.zip,https://gh-proxy.com/https://github.com/earendil-works/pi/releases/download/v1.10.0/pi-windows-x64.zip|
omp|win-arm64|v19.8.6|319|https://github.com/can1357/oh-my-pi/releases/download/v19.8.6/omp-windows-arm64.exe|7ad80bd0fcec4b2df483593c5c3381367f8a259ce9aae621bc7933189fe447c9|https://ghproxy.net/https://github.com/can1357/oh-my-pi/releases/download/v19.8.6/omp-windows-arm64.exe,https://gh-proxy.com/https://github.com/can1357/oh-my-pi/releases/download/v19.8.6/omp-windows-arm64.exe|
omp|win-x64|v18.0.11|159|https://github.com/can1357/oh-my-pi/releases/download/v18.0.11/omp-windows-x64.exe|3402325fff22ab8972d890af28ca4ea6670bfc43aa5a9042b9b02b7ab93e6f6a|https://ghproxy.net/https://github.com/can1357/oh-my-pi/releases/download/v18.0.11/omp-windows-x64.exe,https://gh-proxy.com/https://github.com/can1357/oh-my-pi/releases/download/v18.0.11/omp-windows-x64.exe|
dsh|win-x64|0.3.0rc2|92|https://files.pythonhosted.org/packages/08/8b/14c50463b89eb3da57555e471ed0a1051a85d4bb48da967fe6538f5c1082/deepseek_harness_runtime_bin-0.3.0rc2-py3-none-win_amd64.whl|869fa6783aaf9034771276c6550729380be4cb2414c80a53f5443f076ee1884c|https://mirrors.tuna.tsinghua.edu.cn/pypi/web/packages/08/8b/14c50463b89eb3da57555e471ed0a1051a85d4bb48da967fe6538f5c1082/deepseek_harness_runtime_bin-0.3.0rc2-py3-none-win_amd64.whl,https://mirrors.bfsu.edu.cn/pypi/web/packages/08/8b/14c50463b89eb3da57555e471ed0a1051a85d4bb48da967fe6538f5c1082/deepseek_harness_runtime_bin-0.3.0rc2-py3-none-win_amd64.whl,https://files.pythonhosted.org/packages/08/8b/14c50463b89eb3da57555e471ed0a1051a85d4bb48da967fe6538f5c1082/deepseek_harness_runtime_bin-0.3.0rc2-py3-none-win_amd64.whl|
scoopcore|win-arm64|v0.6.0|2|https://github.com/ScoopInstaller/Scoop/archive/scoop-v0.6.0.zip|77fa70f3133c70a7b17698235130767c3301d072c7ba2deaa2c939014e380875|https://ghproxy.net/https://github.com/ScoopInstaller/Scoop/archive/refs/tags/v0.6.0.zip,https://gh-proxy.com/https://github.com/ScoopInstaller/Scoop/archive/refs/tags/v0.6.0.zip|
scoopcore|win-x64|v0.6.0|2|https://github.com/ScoopInstaller/Scoop/archive/scoop-v0.6.0.zip|77fa70f3133c70a7b17698235130767c3301d072c7ba2deaa2c939014e380875|https://ghproxy.net/https://github.com/ScoopInstaller/Scoop/archive/refs/tags/v0.6.0.zip,https://gh-proxy.com/https://github.com/ScoopInstaller/Scoop/archive/refs/tags/v0.6.0.zip|
switch|win-x64|v5.13.0|9|https://github.com/SaladDay/cc-switch-cli/releases/download/v5.13.0/cc-switch-cli-windows-x64.zip|51c6d5ec9edf9b3423e9e6004ad1feb10bf2c6da6fd84f5470b5b4c2917e02ce|https://ghproxy.net/https://github.com/SaladDay/cc-switch-cli/releases/download/v5.13.0/cc-switch-cli-windows-x64.zip,https://gh-proxy.com/https://github.com/SaladDay/cc-switch-cli/releases/download/v5.13.0/cc-switch-cli-windows-x64.zip|
codex|win-x64|rust-v0.179.0|172|https://registry.npmjs.org/@openai/codex/-/codex-0.179.0-win32-x64.tgz|fb93d6a12cdcccfe29ab9222053492c9099ed246e9601458a8a6e967c971907dc89c46bddd694785810027fc967a6d73136fd86e81de178860a120bc023fa676|https://registry.npmmirror.com/@openai/codex/-/codex-0.179.0-win32-x64.tgz,https://repo.nju.edu.cn/npm/@openai/codex/-/codex-0.179.0-win32-x64.tgz,https://registry.npmjs.org/@openai/codex/-/codex-0.179.0-win32-x64.tgz|8de841b1c6a3615a95f573ea20825d8b1f7f3c545a8dc6ebc5c1e0fcb0c1cf16
claude|win-x64|2.1.353|168|https://registry.npmjs.org/@anthropic-ai/claude-code-win32-x64/-/claude-code-win32-x64-2.1.353.tgz|bc489bbb05ff947f553864ff03898e49302535229e76e63da34bc84129c508a6dcdfc19caecea16c8bae50a7dd025947f0c7ba9df3b6fecffe771ac17c233c4a|https://registry.npmmirror.com/@anthropic-ai/claude-code-win32-x64/-/claude-code-win32-x64-2.1.353.tgz,https://repo.nju.edu.cn/npm/@anthropic-ai/claude-code-win32-x64/-/claude-code-win32-x64-2.1.353.tgz,https://registry.npmjs.org/@anthropic-ai/claude-code-win32-x64/-/claude-code-win32-x64-2.1.353.tgz|
node|win-x64|v24.24.0|40|https://nodejs.org/dist/v24.24.0/node-v24.24.0-win-x64.zip|97cde0e6f2bfc44422cdb37ea507ca06f257b8bd70852ee532d44684e46561fc|https://cdn.npmmirror.com/binaries/node/v24.24.0/node-v24.24.0-win-x64.zip,https://mirrors.tuna.tsinghua.edu.cn/nodejs-release/v24.24.0/node-v24.24.0-win-x64.zip,https://nodejs.org/dist/v24.24.0/node-v24.24.0-win-x64.zip|
llama|win-x64|b13559|28|https://github.com/ggml-org/llama.cpp/releases/download/b13559/llama-b13559-bin-win-cpu-x64.zip|12006875947be52fd210d0b764162e86838ad7624d6e837f9978f5da8a8c8344|https://gh-proxy.com/https://github.com/ggml-org/llama.cpp/releases/download/b13559/llama-b13559-bin-win-cpu-x64.zip,https://ghproxy.net/https://github.com/ggml-org/llama.cpp/releases/download/b13559/llama-b13559-bin-win-cpu-x64.zip|
codex|win-arm64|rust-v0.179.0|192|https://registry.npmjs.org/@openai/codex/-/codex-0.179.0-win32-arm64.tgz|a83d67a2e92aa29997406ecf5f3b4b90418540655919c93e02c479c0e832cc72f79e6487cd3903e7c204875785c0708eba3e1f61c4dd2c39e8ea5a9cd5de7585|https://registry.npmmirror.com/@openai/codex/-/codex-0.179.0-win32-arm64.tgz,https://repo.nju.edu.cn/npm/@openai/codex/-/codex-0.179.0-win32-arm64.tgz,https://registry.npmjs.org/@openai/codex/-/codex-0.179.0-win32-arm64.tgz|0e5247554fdec87255c6c3d660e9f73ed5ed2d5728480d93fc808a7c3778ce6c
claude|win-arm64|2.1.353|180|https://registry.npmjs.org/@anthropic-ai/claude-code-win32-arm64/-/claude-code-win32-arm64-2.1.353.tgz|d27341d713bc54779dfc170e1755deac6ca9f0bbda7d6c921381ed8429742abe255676d1bb10efc638686db4b9a79d3bf7a850c44750103adb7def509597ff6e|https://registry.npmmirror.com/@anthropic-ai/claude-code-win32-arm64/-/claude-code-win32-arm64-2.1.353.tgz,https://repo.nju.edu.cn/npm/@anthropic-ai/claude-code-win32-arm64/-/claude-code-win32-arm64-2.1.353.tgz,https://registry.npmjs.org/@anthropic-ai/claude-code-win32-arm64/-/claude-code-win32-arm64-2.1.353.tgz|
node|win-arm64|v24.24.0|40|https://nodejs.org/dist/v24.24.0/node-v24.24.0-win-arm64.zip|e182bd1026a6811c5ef22d8380dcc0bbb78006f752ee911f830f9b418e0da22f|https://cdn.npmmirror.com/binaries/node/v24.24.0/node-v24.24.0-win-arm64.zip,https://mirrors.tuna.tsinghua.edu.cn/nodejs-release/v24.24.0/node-v24.24.0-win-arm64.zip,https://nodejs.org/dist/v24.24.0/node-v24.24.0-win-arm64.zip|
llama|win-arm64|b13559|16|https://github.com/ggml-org/llama.cpp/releases/download/b13559/llama-b13559-bin-win-cpu-arm64.zip|f70430b18f0005572e36eca161ea98446b8ec534d576eba19bdd8195831c28cd|https://gh-proxy.com/https://github.com/ggml-org/llama.cpp/releases/download/b13559/llama-b13559-bin-win-cpu-arm64.zip,https://ghproxy.net/https://github.com/ggml-org/llama.cpp/releases/download/b13559/llama-b13559-bin-win-cpu-arm64.zip|
qwen|all|3-0.6B-Q8_0|640|https://huggingface.co/Qwen/Qwen3-0.6B-GGUF/resolve/23749fefcc72300e3a2ad315e1317431b06b590a/Qwen3-0.6B-Q8_0.gguf|9465e63a22add5354d9bb4b99e90117043c7124007664907259bd16d043bb031|https://modelscope.cn/models/Qwen/Qwen3-0.6B-GGUF/resolve/master/Qwen3-0.6B-Q8_0.gguf,https://hf-mirror.com/Qwen/Qwen3-0.6B-GGUF/resolve/23749fefcc72300e3a2ad315e1317431b06b590a/Qwen3-0.6B-Q8_0.gguf,https://huggingface.co/Qwen/Qwen3-0.6B-GGUF/resolve/23749fefcc72300e3a2ad315e1317431b06b590a/Qwen3-0.6B-Q8_0.gguf|
'@ -split '\r?\n'
$storeRoot = Join-Path $env:LOCALAPPDATA 'startAIonetap\tools'
$cpu = if ($env:PROCESSOR_ARCHITEW6432) { $env:PROCESSOR_ARCHITEW6432 } else { $env:PROCESSOR_ARCHITECTURE }
$platform = switch ($cpu) { 'AMD64' {'win-x64'} 'ARM64' {'win-arm64'} default {'unsupported'} }

function Get-ArchiveDigest([string]$Path, [string]$Algorithm) {
    $hasher = if ($Algorithm -eq 'SHA512') { [Security.Cryptography.SHA512]::Create() } else { [Security.Cryptography.SHA256]::Create() }
    $stream = [IO.File]::OpenRead($Path)
    try { return [BitConverter]::ToString($hasher.ComputeHash($stream)).Replace('-','') }
    finally { $stream.Dispose(); $hasher.Dispose() }
}

function Get-Bundle([string]$Tool) {
    if ($Tool -eq 'switch' -and $platform -eq 'win-arm64') { throw '此 CLI 未提供原生 Windows ARM64 包。' }
    $row = $assets | Where-Object { $_.StartsWith("$Tool|$platform|") -or $_.StartsWith("$Tool|all|") } | Select-Object -First 1
    if (!$row) { throw "没有适用于 $platform 的 $Tool 安装包。" }
    $id,$os,$version,$size,$url,$hash,$alt,$previous = $row -split '\|'
    $file = switch ($Tool) {
        'dsh' { 'deepseek-harness-sdk-runtime-win-x64.exe' }
        'switch' { 'cc-switch.exe' }
        'scoopcore' { 'scoop.ps1' }
        'qwen' { 'model.gguf' }
        'llama' { 'llama-cli.exe' }
        default { "$Tool.exe" }
    }
    return @{ Id=$id; Version=$version; Size=[int]$size; Url=$url; Hash=$hash; Alt=$alt; Previous=$previous
              Dir=(Join-Path $storeRoot "$id-$version-$os"); File=$file; Archive=($url.Split('/')[-1]) }
}

function Find-Installed($Bundle) {
    $marker = Join-Path $Bundle.Dir '.startai'
    if (Test-Path -LiteralPath $marker -PathType Leaf) {
        $parts = [IO.File]::ReadAllLines($marker)
        if ($parts.Length -ne 2 -or ($parts[0] -ne $Bundle.Hash -and (!$Bundle.Previous -or $parts[0] -ne $Bundle.Previous))) { return }
        $file = [IO.Path]::GetFullPath((Join-Path $Bundle.Dir $parts[1]))
        if ($file.StartsWith($Bundle.Dir+'\',[StringComparison]::OrdinalIgnoreCase) -and
            [IO.Path]::GetFileName($file) -eq $Bundle.File -and [IO.File]::Exists($file)) { return $file }
    }
}

# The mirror prefix can point at a Gitee release directory or an HTTPS file server.
function Test-PackageUrl([string]$Url) {
    if ($Url -cnotmatch '^https://([A-Za-z0-9.-]+\.[A-Za-z]{2,})(?:/[^\s\\"]*)?$') { return $false }
    $domain = $Matches[1]
    return ($domain -notmatch '(^|\.)(github\.com|githubusercontent\.com|githubassets\.com|github\.io|githubapp\.com)$')
}

function Get-Sources($Bundle) {
    $base = $env:STARTAI_MIRROR
    if (!$base) { $base = '' }
    if ($base) {
        if (!(Test-PackageUrl $base) -or $base -cnotmatch '^https://[a-zA-Z0-9.-]+(?:/[-a-zA-Z0-9._~]+)*/?$' -or $base.Contains('..')) {
            throw '下载源无效，请使用无参数的 HTTPS 目录地址。'
        }
        $base.TrimEnd('/') + '/' + $Bundle.Archive
    }
    if ($env:STARTAI_MIRROR_ONLY -eq '1') { return }
    $sources = @($Bundle.Alt -split ',')
    if ($Bundle.Id -eq 'qwen' -and $env:STARTAI_MODEL_MIRROR -eq '1') {
        $sources = @($sources | Where-Object { $_ -like 'https://hf-mirror.com/*' }) + @($sources | Where-Object { $_ -notlike 'https://hf-mirror.com/*' })
    }
    $sources
}

function Get-SourceLabel($Bundle) {
    if ($env:STARTAI_CACHE -and (Test-Path -LiteralPath (Join-Path $env:STARTAI_CACHE $Bundle.Archive) -PathType Leaf)) { return '本地缓存' }
    if ($env:STARTAI_OFFLINE -eq '1') { return '离线缓存缺失' }
    $hosts = @(Get-Sources $Bundle | ForEach-Object { ([uri]$_).Host })
    if (!$hosts.Count) { return '未设置专用镜像' }
    return ($hosts -join ' → ')
}

function Save-FromSource([string]$Url, [string]$Dest) {
    # Never auto-follow redirects. Check every target before connecting.
    $curl = Join-Path $env:SystemRoot 'System32\curl.exe'
    for ($hop=0; $hop -lt 7; $hop++) {
        if (!(Test-PackageUrl $Url)) { throw '不允许的跳转' }
        if (Test-Path -LiteralPath $curl -PathType Leaf) {
            $result = & $curl -q -fS --progress-bar --proto '=https' --connect-timeout 12 --max-time 1200 --speed-limit 2048 --speed-time 60 -A 'startAIonetap/2.6' -w '%{http_code} %{redirect_url}' -o $Dest $Url
            if ($LASTEXITCODE -ne 0) { throw '网络请求失败' }
            if ($result -match '^200(?: |$)') { return }
            if ($result -notmatch '^30[12378] (https://.+)$') { throw '镜像响应无效' }
            $Url = $Matches[1]
        } else {
            $req = [Net.HttpWebRequest]::Create($Url)
            $req.AllowAutoRedirect = $false
            $req.Timeout = 20000
            $req.ReadWriteTimeout = 40000
            $req.UserAgent = 'startAIonetap/2.6'
            $response = $req.GetResponse()
            try {
                if ([int]$response.StatusCode -eq 200) {
                    $out = [IO.File]::Create($Dest)
                    try { $response.GetResponseStream().CopyTo($out) } finally { $out.Dispose() }
                    return
                }
                $next = $response.Headers['Location']
                if (!$next -or [int]$response.StatusCode -notin 301,302,303,307,308) { throw '镜像响应无效' }
                $Url = [uri]::new([uri]$Url,$next).AbsoluteUri
            } finally { $response.Dispose() }
        }
    }
    throw '跳转过多'
}

function Receive-Archive($Bundle, [string]$Dest) {
    $algorithm = if ($Bundle.Hash.Length -eq 128) { 'SHA512' } else { 'SHA256' }
    if ($env:STARTAI_CACHE) {
        $cached = Join-Path $env:STARTAI_CACHE $Bundle.Archive
        if (Test-Path -LiteralPath $cached -PathType Leaf) {
            Write-Host "  使用离线文件  $($Bundle.Archive)"
            Copy-Item -LiteralPath $cached -Destination $Dest
            if ((Get-ArchiveDigest $Dest $algorithm) -ne $Bundle.Hash) { throw "离线文件校验失败，已停止。请重新获取 $($Bundle.Archive) 并替换缓存中的损坏文件。" }
            return
        }
    }
    if ($env:STARTAI_OFFLINE -eq '1') { throw "离线目录缺少 $($Bundle.Archive)" }
    foreach ($url in @(Get-Sources $Bundle)) {
        Write-Host "  正在下载  $(([uri]$url).Host)  $($Bundle.Archive)"
        try {
            Save-FromSource $url $Dest
            if ((Get-ArchiveDigest $Dest $algorithm) -eq $Bundle.Hash) { return }
            Write-Host '文件校验失败，已拒绝该副本。' -ForegroundColor Yellow
        } catch { Write-Host '镜像请求失败或跳转不受支持。' -ForegroundColor Yellow }
    }
    throw "无可用镜像。可将 $($Bundle.Archive) 放入启动器旁的 cache 目录，或设置 STARTAI_CACHE。"
}

function Install-Bundle($Bundle) {
    $null = New-Item -ItemType Directory -Force -Path $storeRoot
    if (Test-Path -LiteralPath $Bundle.Dir) { throw "保留已存在的目录，请先检查 $($Bundle.Dir)" }
    $tmp = Join-Path $storeRoot ([guid]::NewGuid().ToString('N'))
    $null = New-Item -ItemType Directory -Path $tmp
    try {
        $archive = Join-Path $tmp $Bundle.Archive
        Receive-Archive $Bundle $archive
        $dir = Join-Path $tmp 'payload'
        $null = New-Item -ItemType Directory -Path $dir
        if ($Bundle.Id -in 'qwen','omp') {
            Move-Item -LiteralPath $archive -Destination (Join-Path $dir $Bundle.File)
        } else {
            $tar = Find-Program 'tar'
            if (!$tar) { throw '需要 Windows 自带的 tar.exe。' }
            & $tar -xf $archive -C $dir
            if ($LASTEXITCODE -ne 0) { throw '解包失败，请检查剩余磁盘空间。' }
        }
        $candidate = Get-ChildItem -LiteralPath $dir -File -Recurse -Filter $Bundle.File | Select-Object -First 1
        if (!$candidate) { throw '安装包目录与预期不符。' }
        $relative = $candidate.FullName.Substring($dir.Length+1)
        [IO.File]::WriteAllLines((Join-Path $dir '.startai'),[string[]]@($Bundle.Hash,$relative))
        [IO.Directory]::Move($dir,$Bundle.Dir)
        Write-Host "  已校验并安装  $($Bundle.Id)  $($Bundle.Version)" -ForegroundColor Green
    } finally {
        if (Test-Path -LiteralPath $tmp) { Remove-Item -LiteralPath $tmp -Recurse -Force }
    }
}

function Find-ManagedTool($Bundle) {
    if ($scoopTools -and $scoopTools.Contains($Bundle.Id)) {
        $file = Find-Installed (Get-ScoopBundle $Bundle)
        if ($file) { return $file }
    }
    Find-Installed $Bundle
}

function Resolve-Tools([string[]]$Names) {
    $paths = @{}
    $needed = @()
    $mb = 0
    $network = 0
    $absent = @()
    foreach ($name in $Names) {
        $b = Get-Bundle $name
        $file = Find-ManagedTool $b
        if (!$file -and $name -in @('codex','claude','node','pi','omp','dsh')) {
            $file = Find-Program $name
            if ($file -and $name -eq 'node' -and !$preview) {
                $ver = & $file -v 2>$null
                if ("$ver" -notmatch '^v(2[0-9]|[3-9][0-9])\.') { $file = $null }
            }
        }
        if ($file) {
            Write-Host "  复用  $name  $file"
            $paths[$name] = $file
        } else {
            $needed += $b
            $mb += $b.Size
            if (!$env:STARTAI_CACHE -or ![IO.File]::Exists((Join-Path $env:STARTAI_CACHE $b.Archive))) {
                $network += $b.Size
                $absent += $b.Archive
            }
            Write-Host "  准备  $name  $($b.Version)  约 $($b.Size) MB  $(Get-SourceLabel $b)"
        }
    }
    if ($needed.Count) {
        Write-Host "  安装包约 $mb MB  ·  还需下载约 $network MB  ·  $storeRoot"
        if ($preview) { return }
        if ($env:STARTAI_OFFLINE -eq '1' -and $absent.Count) {
            throw "离线目录缺少 $($absent -join '、')。请完整解压离线包，再重试。"
        }
        if (@($needed | Where-Object { $_.Id -notin 'qwen','omp' }).Count -and !(Find-Program 'tar')) {
            throw '缺少解压工具 tar.exe，请检查 Windows 系统工具后重试。'
        }
        $free = [IO.DriveInfo]::new([IO.Path]::GetPathRoot($storeRoot)).AvailableFreeSpace
        if ($free -lt (($mb * 3 + 100) * 1MB)) { throw '空间不足，请预留约三倍下载体积用于解包。' }
        if ((Read-Choice '仅安装以上缺少的组件？[y/N]') -ne 'y') { return }
        foreach ($b in $needed) {
            Install-Bundle $b
            $paths[$b.Id] = Find-Installed $b
            if (!$paths[$b.Id]) { throw '未找到安装结果。' }
        }
    }
    if (!$preview) { return $paths }
}

# For the user's existing Git-backed Scoop installation only.
function Test-ScoopRemote([string]$Url) {
    if ($env:STARTAI_OFFLINE -eq '1') { throw '离线模式不能验证新镜像，仍可恢复备份。' }
    $req = [Net.HttpWebRequest]::Create("$Url/info/refs?service=git-upload-pack")
    $req.AllowAutoRedirect = $false
    $req.Timeout = 15000
    $req.ReadWriteTimeout = 15000
    $response = $req.GetResponse()
    try {
        if ([int]$response.StatusCode -ne 200) { throw 'Git 服务未响应。' }
        $reader = [IO.StreamReader]::new($response.GetResponseStream())
        try {
            if ($reader.ReadLine() -notmatch '^[0-9a-f]{4}# service=git-upload-pack$') { throw '无效的 Git 服务。' }
        } finally { $reader.Dispose() }
    } finally { $response.Dispose() }
}

function Get-ScoopRemote([string]$Key) {
    if ($Key -eq 'scoop') {
        $value = & $scoopPS -NoProfile -File $entry config SCOOP_REPO
        if ($LASTEXITCODE) { throw '读取 Scoop 配置失败。' }
        if ("$value" -match 'is not set$') { return 'unset' }
    } else {
        $bucket = Join-Path $scoopBase "buckets\$Key"
        if (!(Test-Path -LiteralPath (Join-Path $bucket '.git') -PathType Container)) { return }
        $value = & $git -C $bucket config --local --get-all remote.origin.url
        if ($LASTEXITCODE -or @($value).Count -ne 1) { throw "请检查 $Key 的 origin 配置。" }
    }
    return ("$value").Trim()
}

function Set-ScoopRemote([string]$Key,[string]$Url) {
    if ($Key -eq 'scoop') {
        if ($Url -eq 'unset') { & $scoopPS -NoProfile -File $entry config rm SCOOP_REPO | Out-Null }
        else { & $scoopPS -NoProfile -File $entry config SCOOP_REPO $Url | Out-Null }
    } else {
        $bucket = Join-Path $scoopBase "buckets\$Key"
        & $git -C $bucket config --local remote.origin.url $Url
    }
    if ($LASTEXITCODE -or (Get-ScoopRemote $Key) -cne $Url) { throw "无法写入或验证 $Key。" }
}

function Invoke-ScoopMirror([string]$Shim) {
    $scoopBase = Split-Path (Split-Path $Shim)
    $entry = Join-Path $scoopBase 'apps\scoop\current\bin\scoop.ps1'
    $scoopPS = Join-Path $PSHOME 'powershell.exe'
    if (!(Test-Path -LiteralPath $scoopPS)) { $scoopPS = Join-Path $PSHOME 'pwsh.exe' }
    if (!(Test-Path -LiteralPath $entry -PathType Leaf) -or
        ($env:SCOOP -and [IO.Path]::GetFullPath($env:SCOOP).TrimEnd('\') -ne $scoopBase)) {
        throw '未能确认系统 Scoop 的根目录，已保留现有配置。'
    }
    $git = Find-Program git
    if (!$git) { throw '需要 Git 才能管理 Scoop 仓库。' }
    $keys = [ordered]@{scoop='scoop';main='main';extras='extras';versions='versions';java='java';nonportable='nonportable';'nerd-fonts'='scoop-nerd-fonts';nirsoft='nirsoft';php='php';sysinternals='scoop-sysinternals';games='scoop-games'}
    $baseUrl = (($catalog | Where-Object { $_.StartsWith('scoop|') } | Select-Object -First 1) -split '\|')[2]
    if ($baseUrl -ne 'https://mirror.nju.edu.cn/git/scoop/') { throw '缺少受支持的 Scoop 镜像。' }
    $action = $env:STARTAI_SOURCE
    Write-Host "  系统 Scoop  $scoopBase"
    Write-Host '  仅更改核心更新地址及已安装的官方 bucket。不会下载更新、删除仓库或改变软件安装包地址。'
    if (!$action) {
        $index = Select-MenuItem @('南京大学 · MirrorZ','恢复原始更新地址') '选择操作'
        if ($index -lt 0) { return }
        $action = @($baseUrl,'restore')[$index]
    }
    $restore = $action -eq 'restore'
    if (!$restore -and $action -ne $baseUrl) { throw '未知镜像。' }
    $backup = Join-Path $env:LOCALAPPDATA 'startAIonetap\scoop-remotes.json'
    $originals = @{}
    if (Test-Path -LiteralPath $backup) {
        $data = [IO.File]::ReadAllText($backup) | ConvertFrom-Json
        if ($data.root -ne $scoopBase) { throw '备份属于另一个 Scoop 目录。' }
        foreach ($p in $data.urls.psobject.Properties) {
            if (!$keys.Contains($p.Name)) { throw '无法识别备份。' }
            $originals[$p.Name] = $p.Value
        }
    } elseif ($restore) { throw '尚无 Scoop 镜像备份。' }
    $steps = @()
    foreach ($key in $keys.Keys) {
        if ($restore -and !$originals.ContainsKey($key)) { continue }
        $old = Get-ScoopRemote $key
        $new = $baseUrl + $keys[$key] + '.git'
        $repo = switch ($key) {
            'nerd-fonts' {'matthewjberger/scoop-nerd-fonts'}
            default { "ScoopInstaller/$key" }
        }
        $pattern = '^https://github\.com/' + [regex]::Escape($repo) + '(\.git)?/?$'
        if ($restore) {
            $target = $originals[$key]
            if ($target -notmatch $pattern -and !($key -eq 'scoop' -and $target -eq 'unset')) { throw '备份不符合预期。' }
            if ($old -eq $target) { continue }
            if ($old -ne $new) { throw "$key 已被外部修改或移除。未覆盖，保留备份。" }
        } else {
            if (!$old -or $old -eq $new) { continue }
            if ($old -notmatch $pattern -and !($key -eq 'scoop' -and $old -eq 'unset')) {
                Write-Host "  跳过自定义来源  $key"
                continue
            }
            if (!$originals.ContainsKey($key)) { $originals[$key] = $old }
            $target = $new
        }
        $steps += @{Key=$key;Before=$old;After=$target}
        Write-Host "  $key  $old  →  $target"
    }
    if (!$steps.Count) {
        Write-Host '无需更改。'
        if ($restore -and !$preview -and (Read-Choice '所有地址都已恢复。清除旧备份？[y/N]') -eq 'y') {
            Remove-Item -LiteralPath $backup
        }
        return
    }
    if ($preview -or (Read-Choice '永久写入上述更新地址？[y/N]') -ne 'y') { return }
    if (!$restore) {
        foreach ($step in $steps) {
            Write-Host "  正在验证  $($step.Key)"
            Test-ScoopRemote $step.After
        }
        $null = New-Item -ItemType Directory -Force -Path (Split-Path $backup)
        $json = @{root=$scoopBase;urls=$originals} | ConvertTo-Json
        [IO.File]::WriteAllText($backup,$json)
    }
    $undo = @()
    try {
        foreach ($step in $steps) {
            if ((Get-ScoopRemote $step.Key) -ne $step.Before) { throw '配置已变化。' }
            $undo = @($step) + $undo
            Set-ScoopRemote $step.Key $step.After
        }
    } catch {
        foreach ($step in $undo) {
            try { Set-ScoopRemote $step.Key $step.Before } catch { Write-Warning "回滚失败  $($step.Key)" }
        }
        throw "写入失败，已尝试回滚。请核对备份  $backup"
    }
    if ($restore) { Remove-Item -LiteralPath $backup; Write-Host '已恢复 Scoop 更新地址。' }
    else { Write-Host '已保存。下次 scoop update 时使用新源。' }
}

function Invoke-ModuleSwitch {
    $bundle = Get-Bundle 'switch'
    Write-Host "  CC Switch CLI  ·  SaladDay/cc-switch-cli  ·  $($bundle.Version)"
    Write-Host "  $($bundle.Archive)  ·  SHA-256  $($bundle.Hash)"
    $paths = Resolve-Tools @('switch')
    if (!$paths) { return }
    $exe = $paths['switch']
    Write-Host "  可执行文件  $exe"
    Write-Host '  启动后可管理编程助手的配置和密钥。已有配置请先备份。'
    if ((Read-Choice '打开 CC Switch CLI 交互界面？[y/N]') -eq 'y') {
        $oldPath = $env:PATH
        try {
            foreach ($name in 'codex','claude','node','pi','omp') {
                $tool = Find-ManagedTool (Get-Bundle $name)
                if ($tool) { $env:PATH = (Split-Path $tool) + ';' + $env:PATH }
            }
            & $exe
            if ($LASTEXITCODE -ne 0) { throw "CC Switch CLI 已退出，代码 $LASTEXITCODE。" }
        } finally { $env:PATH = $oldPath }
    }
}

function Invoke-ModuleProviders {
    $rows = @($catalog | Where-Object { $_ -match '^(third_party|aggregator)\|' })
    Write-Host "  CC Switch  ·  $($rows.Count) 个预设  ·  第三方站点需自行核实"
    Write-Host '  1  第三方中转    2  聚合平台    3  自定义网址    0  返回'
    $query = Read-Choice '输入编号或直接搜索站名'
    if ($query -eq '0' -or !$query) { return }
    if ($query -eq '3') {
        $url = Read-Choice '输入站点域名或 HTTPS 网址（不含参数和密钥），回车取消'
        if (!$url) { return }
        if ($url -notmatch '^https://') { $url = "https://$url" }
        if ($url -cnotmatch '^https://(?:[a-zA-Z0-9](?:[a-zA-Z0-9-]{0,61}[a-zA-Z0-9])?\.)+[a-zA-Z]{2,63}(?::[1-9][0-9]{0,4})?(?:/[a-zA-Z0-9._~/-]*)?$' -or
            ![uri]::IsWellFormedUriString($url,[UriKind]::Absolute)) { throw '网址无效。请使用 HTTPS 域名，不含账号、参数或片段。' }
        Write-Host '在该站的令牌管理和模型列表页查找密钥、接口地址及模型 ID。请勿在终端粘贴密钥。'
        Open-WebPage $url
        return
    }
    $matchesList = @($rows | Where-Object {
        $kind, $name, $rest = $_ -split '\|',3
        if ($query -eq '1') { $kind -eq 'third_party' }
        elseif ($query -eq '2') { $kind -eq 'aggregator' }
        else { $name.IndexOf($query,[StringComparison]::OrdinalIgnoreCase) -ge 0 }
    })
    if (!$matchesList.Count) { Write-Host '未找到站点，可用自定义网址。'; return }
    $labels = @($matchesList | ForEach-Object { $fields = $_ -split '\|'; "$($fields[1])  $(([uri]$fields[2]).Host)" })
    $index = Select-MenuItem $labels '选择服务商'
    if ($index -lt 0) { return }
    $kind, $name, $entry, $models, $claude, $codex, $example = $matchesList[$index] -split '\|'
    Write-Host "$name · 请核对域名，在网站登录、创建 API Key 并查看可用模型。"
    Open-WebPage $entry
    if ($models) { Open-WebPage $models }
    if ($claude) { Write-Host "Claude Code 接口  $claude" }
    if ($codex) { Write-Host "Codex 接口  $codex" }
    if ($example) { Write-Host "Codex 预设模型示例  $example（权限以控制台为准）" }
    Write-Host '把密钥和模型 ID 填入 CC Switch。请勿在终端粘贴密钥。' -ForegroundColor Cyan
}

function Get-Registry([string]$Exe, [string]$Tool) {
    $ErrorActionPreference = 'Continue'
    if ($Tool -like 'pip*') {
        $out = & $Exe config --user get global.index-url 2>&1
        if ($LASTEXITCODE -ne 0 -and "$out" -match 'No such key') { return 'unset' }
    } else {
        $scope = if ($Tool -eq 'npm') { '--location=user' } else { '--global' }
        $out = & $Exe config get registry $scope 2>$null
    }
    if ($LASTEXITCODE -ne 0) { throw '无法读取现有配置，已停止。' }
    $value = ("$out").Trim()
    if ($value -in @('undefined','null','')) { return 'unset' }
    if ($value -notmatch '^https?://[a-z0-9.-]+(:[0-9]+)?(/[a-z0-9._~/-]*)?$') {
        throw '原源地址含认证信息或特殊格式，为保护配置已停止。'
    }
    return $value
}

function Set-Registry([string]$Exe, [string]$Tool, [string]$Value) {
    if ($Value -ne 'unset' -and $Value -notmatch '^https?://[a-z0-9.-]+(:[0-9]+)?(/[a-z0-9._~/-]*)?$') {
        throw '备份格式无效。'
    }
    if ($Tool -like 'pip*') {
        if ($Value -eq 'unset') { & $Exe config --user unset global.index-url }
        else { & $Exe config --user set global.index-url $Value }
    } else {
        $scope = if ($Tool -eq 'npm') { '--location=user' } else { '--global' }
        if ($Value -eq 'unset') { & $Exe config delete registry $scope }
        else { & $Exe config set registry $Value $scope }
    }
    if ($LASTEXITCODE -ne 0) { throw '写入失败，请检查权限和包管理器版本。' }
}

function Invoke-ModuleMirrors {
    $available = @{}
    foreach ($tool in 'winget','scoop','choco','npm','pnpm','yarn','bun','pip','pip3','uv','pipx','conda','cargo','dotnet') {
        $path = Find-Program $tool
        if ($path) { $available[$tool] = $path }
    }
    Write-Host ('已检测到  ' + (($available.Keys | Sort-Object) -join '  '))
    $choices = @('npm','pnpm','pip','pip3','scoop' | Where-Object { $available.ContainsKey($_) })
    if ($choices -contains 'pip') { $choices = @($choices | Where-Object { $_ -ne 'pip3' }) }
    if (!$choices.Count) { Write-Host '未找到支持永久换源的 npm、pnpm、pip 或系统 Scoop。'; return }
    Write-Host '将永久修改所选工具的当前用户配置。项目配置或环境变量可能覆盖默认源。'
    if ($env:STARTAI_MANAGER) {
        $i = [Array]::IndexOf($choices,$env:STARTAI_MANAGER)
        if ($i -lt 0) { throw '未检测到指定包管理器。' }
    } else { $i = Select-MenuItem $choices '选择包管理器' }
    if ($i -lt 0) { return }
    $tool = $choices[$i]
    $exe = $available[$tool]
    if ($tool -eq "scoop") { Invoke-ScoopMirror $exe; return }
    $kind = if ($tool -like 'pip*') { 'pypi' } else { 'npm' }
    $rows = @($catalog | Where-Object { $_.StartsWith("$kind|") })
    $labels = @($rows | ForEach-Object { ($_ -split '\|')[1,2] -join '  ' }) + @('恢复首次换源前的配置')
    if ($env:STARTAI_SOURCE) {
        $i = [Array]::IndexOf(@($rows | ForEach-Object { ($_ -split '\|')[2] }) + @('restore'),$env:STARTAI_SOURCE)
        if ($i -lt 0) { throw '镜像不在当前清单中。' }
    } else { $i = Select-MenuItem $labels '选择 MirrorZ 镜像或恢复' }
    if ($i -lt 0) { return }
    $restore = $i -eq $rows.Count
    $state = Join-Path $env:LOCALAPPDATA 'startAIonetap'
    $key = $tool -replace '^pip3$','pip'
    $backup = Join-Path $state "$key.registry"
    if ($restore) {
        if (!(Test-Path -LiteralPath $backup)) { throw '尚无备份。' }
        $target = [IO.File]::ReadAllText($backup).Trim()
    } else { $target = ($rows[$i] -split '\|')[2] }
    if ($target -ne 'unset' -and $target -notmatch '^https?://[a-z0-9.-]+(:[0-9]+)?(/[a-z0-9._~/-]*)?$') { throw '配置值无效。' }
    Write-Host "$tool  →  $target  （用户级永久设置）" -ForegroundColor Cyan
    if ($preview -or (Read-Choice '确认写入？[y/N]') -ne 'y') { return }
    if ($kind -eq 'npm' -and $env:npm_config_registry) { throw '请先解除 npm_config_registry 环境变量覆盖。' }
    if ($kind -eq 'pypi' -and $env:PIP_INDEX_URL) { Write-Host '注意，PIP_INDEX_URL 可能优先于用户配置。' }
    if (!$restore) {
        Write-Host '正在检查镜像…'
        $ProgressPreference = 'SilentlyContinue'
        $test = if ($kind -eq 'npm') { 'is-number' } else { 'pip/' }
        try {
            $probe = Invoke-WebRequest -UseBasicParsing -Uri ($target + $test) -TimeoutSec 12
            $body = $probe.Content
            if ($body -is [byte[]]) { $body = [Text.Encoding]::UTF8.GetString($body) }
            if ($kind -eq 'npm') {
                if (($body | ConvertFrom-Json).name -ne 'is-number') { throw 'npm' }
            } elseif ($body -notmatch 'pip-[0-9]') { throw 'pip' }
        } catch { throw '目标镜像未返回有效包信息，未更改配置。请改选其他镜像。' }
    }
    $null = New-Item -ItemType Directory -Force -Path $state
    Push-Location -LiteralPath $state
    try {
        $old = Get-Registry $exe $tool
        if ($old -ne $target) {
            if (!$restore -and !(Test-Path -LiteralPath $backup)) {
                [IO.File]::WriteAllText($backup, $old, [Text.Encoding]::ASCII)
            }
            Set-Registry $exe $tool $target
            if ((Get-Registry $exe $tool) -ne $target) { throw '写入后读回不一致，请检查配置。备份已保留。' }
        }
        if ($restore) { Remove-Item -LiteralPath $backup; Write-Host '原配置已恢复。' }
        else { Write-Host '已确认用户级默认源。再次选择此工具可恢复。' -ForegroundColor Green }
    } finally { Pop-Location }
}

function Invoke-ModuleLocal ([string]$Question) {
    Write-Host '  本地对话  /  Qwen3 0.6B · 轻量问答，建议至少 4 GB 内存'
    Write-Host '  使用 llama.cpp 在本机推理，不启动网络服务。输入 /exit 返回。'
    if ($env:STARTAI_MODEL_MIRROR -eq '1') { Write-Host '  模型优先使用 hf-mirror.com，校验值与原站相同。' }
    $paths = Resolve-Tools @('llama','qwen')
    if (!$paths) { return }
    $extra = @()
    if ($Question) { $extra = @('--temp','0','-p',$Question) }
    Write-Host '  正在载入模型。看到 > 后输入中文，按回车发送。输入 /exit 返回。' -ForegroundColor Cyan
    & $paths.llama -m $paths.qwen --offline -c 4096 --reasoning off --no-warmup --simple-io --log-disable --no-show-timings @extra
    if ($LASTEXITCODE -ne 0) { throw '模型未能正常退出，请检查内存、CPU 支持和模型文件。' }
}

function Invoke-ModuleCode {
    $rows = @'
codex|Codex CLI|代码审查|适合用 OpenAI 模型读仓库、改代码和运行测试。可以先审阅变更，再决定是否应用。|可用 ChatGPT 账号或 API Key。适合已有 OpenAI 工作流的项目。
claude|Claude Code|跨文件改动|适合用 Claude 梳理大型项目、规划重构并联动修改多个文件。可用 CLAUDE.md 约定项目规则。|使用 Claude 账号或 API。Windows 部分功能需要 Git for Windows。
pi|Pi|精简可扩展|适合自己搭建工作流。基础工具负责读写、编辑和执行命令，模型、技能和扩展由你选择。|计划模式和子代理可通过扩展补充。Windows 执行 Bash 命令需要 Bash 环境。
omp|Oh My Pi|内置协作工具|Pi 的增强分支。内置子代理和代码导航，适合把复杂任务拆开处理，减少手动装扩展的步骤。|独立命令 omp，无需先安装 Pi。Windows x64 约 159 MB，部分功能依赖语言服务器。
dsh|DeepSeek Harness|浏览器工作台|适合在浏览器中使用 DeepSeek、管理会话和插件。启动 dsh web，只监听本机回环地址。|使用候选版运行包，自带 Node 环境。首次在工作台配置服务，终端按 Ctrl+C 停止。
'@ -split '\r?\n'
    $ids = @($rows | ForEach-Object { ($_ -split '\|')[0] })
    if ($env:STARTAI_ASSISTANT) {
        $i = [array]::IndexOf($ids,$env:STARTAI_ASSISTANT)
        if ($i -lt 0) { throw '不支持的编程助手。' }
    } else {
        $i = Select-MenuItem @($rows | ForEach-Object { ($_ -split '\|')[1,2,3] -join '  ' }) '选择编程助手'
    }
    if ($i -lt 0) { return }
    $name,$title,$tag,$summary,$note = $rows[$i] -split '\|'
    Write-Host "  $title  ·  $name  ·  $tag"
    Write-Host "  $summary"
    Write-Host "  $note"
    if ($name -in 'claude','pi' -and !(Find-Program 'git') -and !$preview -and $env:STARTAI_OFFLINE -ne '1') {
        if ((Read-Choice '打开 Git for Windows 下载页？[y/N]') -eq 'y') { Open-WebPage 'https://git-scm.com/download/win' }
    }
    if ($name -eq 'dsh' -and $platform -eq 'win-arm64') {
        $exe = Find-Program 'dsh'
        if (!$exe) { throw '此版没有 Windows ARM64 的 dsh 包。可复用已安装的 dsh。' }
        if ($preview) { Write-Host "  $exe"; return }
    } else {
        $paths = Resolve-Tools @($name)
        if (!$paths) { return }
        $exe = $paths[$name]
    }
    Write-Host "  启动文件  $exe"
    $oldHome = $env:DSH_HOME
    try {
        if ($name -eq 'dsh' -and !$oldHome) { $env:DSH_HOME = Join-Path $env:LOCALAPPDATA 'startAIonetap\dsh' }
        # Keep the version probe away from the caller's project and system directory.
        Push-Location -LiteralPath (Split-Path -LiteralPath $exe)
        try { & $exe --version } finally { Pop-Location }
        if ($LASTEXITCODE -ne 0) { throw '版本检测失败，请检查工具和系统依赖。' }
        Write-Host "  当前工作目录  $($PWD.Path)"
        Write-Host '  编程助手可以读写文件。只选择可信项目，首次使用按提示登录。'
        $choice = Read-Choice '输入 1 新建练习目录，2 选择已有项目，3 使用当前目录，回车取消'
        if ($choice -eq '1') {
            $project = Join-Path $env:LOCALAPPDATA ('startAIonetap\projects\practice-' + [guid]::NewGuid().ToString('N').Substring(0,8))
        } elseif ($choice -in '2','3') {
            $inputPath = if ($choice -eq '2') { (Read-Choice '粘贴项目文件夹路径').Trim('"') } else { $PWD.Path }
            if (!$inputPath) { return }
            $item = Get-Item -LiteralPath $inputPath -Force
            if (!$item.PSIsContainer -or $item.PSProvider.Name -ne 'FileSystem' -or !$item.Parent) { throw '请选具体项目文件夹。' }
            $project = $item.FullName
            for ($dir=$item; $dir; $dir=$dir.Parent) {
                if ($dir.FullName -eq $env:SystemRoot -or ($dir.Attributes -band [IO.FileAttributes]::ReparsePoint)) {
                    throw '请在 Windows 系统目录和链接目录以外，选择一个真实的项目文件夹。'
                }
            }
        } else { return }
        Write-Host "  将使用  $project"
        if ((Read-Choice '确认在这里启动？[y/N]') -ne 'y') { return }
        if ($choice -eq '1') { $null = New-Item -ItemType Directory -Path $project }
        Push-Location -LiteralPath $project
        try {
            if ($name -eq 'dsh') {
                & $exe web --host 127.0.0.1 --port 0
            } else { & $exe }
            if ($LASTEXITCODE -ne 0) { Write-Host "  $title 已退出，代码 $LASTEXITCODE。" }
        } finally { Pop-Location }
    } finally { $env:DSH_HOME = $oldHome }
}

function Invoke-ModuleCloud {
    Write-Host '  仅支持 HTTPS 的 OpenAI 兼容 Chat Completions 接口。'
    Write-Host '  选 2 可先到服务商网站获取密钥。只在独立的隐藏输入提示下输入密钥。'
    $query = $env:STARTAI_ENDPOINT
    if (!$query) { $query = Read-Choice '输入站名、HTTPS API 根地址，或输入 ? 打开中转站目录' }
    if ($query -eq '?') {
        Invoke-ModuleProviders
        $query = Read-Choice '输入站名或 HTTPS API 根地址，回车返回'
    }
    if (!$query) { return }
    if ($query -match '^https://') { $endpoint = $query }
    else {
        $options = @($catalog | Where-Object {
            $f = $_ -split '\|'
            $f[0] -in @('third_party','aggregator') -and $f[5] -and $f[1].IndexOf($query,[StringComparison]::OrdinalIgnoreCase) -ge 0
        })
        if (!$options.Count) { Write-Host '没有匹配的接口，请自行填写服务商提供的 API 根地址。'; return }
        $i = Select-MenuItem @($options | ForEach-Object { ($_ -split '\|')[1,5] -join '  ' }) '选择接口'
        if ($i -lt 0) { return }
        $endpoint = ($options[$i] -split '\|')[5]
    }
    if ($endpoint -cnotmatch '^https://[a-zA-Z0-9.-]+\.[a-zA-Z]{2,63}(:[0-9]{1,5})?(/[a-zA-Z0-9._~/-]*)?$') { throw '只接受无账号、参数和片段的 HTTPS 域名。' }
    Write-Host "  目标  $endpoint"
    $paths = Resolve-Tools @('node')
    if (!$paths) { return }
    $client = @'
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
'@
    $tmp = Join-Path ([IO.Path]::GetTempPath()) (([guid]::NewGuid().ToString('N'))+'.cjs')
    try {
        [IO.File]::WriteAllText($tmp,$client,[Text.UTF8Encoding]::new($false))
        & $paths.node $tmp $endpoint
    } finally { if (Test-Path -LiteralPath $tmp) { Remove-Item -LiteralPath $tmp -Force } }
}

function Invoke-ModuleDoctor {
    Write-Host "  Windows $platform  ·  PowerShell $($PSVersionTable.PSVersion)" -ForegroundColor Cyan
    $free = [IO.DriveInfo]::new([IO.Path]::GetPathRoot($storeRoot)).AvailableFreeSpace
    Write-Host ('  组件盘可用空间  {0:N1} GB' -f ($free / 1GB))
    try {
        $ram = (Get-CimInstance Win32_ComputerSystem -ErrorAction Stop).TotalPhysicalMemory
        Write-Host ('  物理内存  {0:N1} GB' -f ($ram / 1GB))
        if ($ram -lt 3.5GB) { Write-Host '  内存较小，建议使用云端对话。' }
    } catch { Write-Host '  无法读取内存信息。' }
    $found = @()
    foreach ($id in 'winget','scoop','npm','pnpm','pip','pip3','uv','git','node','curl','tar','codex','claude','pi','omp','dsh','ollama') {
        if (Find-Program $id) { $found += $id }
    }
    Write-Host "  系统命令  $($found -join '  ')"
    if ('tar' -notin $found) { Write-Host '  缺少 tar.exe，无法解压组件。' }
    if ('git' -notin $found) { Write-Host '  未找到 Git，使用编程助手前建议安装。' }
    if ($env:PIP_INDEX_URL -or $env:npm_config_registry) { Write-Host '  存在可能覆盖默认源的环境变量。' }
    if ($platform -eq 'unsupported') { Write-Host '  此架构没有预编译组件。' ; return }
    Write-Host "  托管目录  $storeRoot"
    foreach ($id in 'llama','qwen','codex','claude','node','switch','scoopcore','pi','omp','dsh') {
        if ($id -in 'switch','dsh' -and $platform -ne 'win-x64') { continue }
        $b = Get-Bundle $id
        if ($scoopTools -and $scoopTools.Contains($id) -and (Find-Installed (Get-ScoopBundle $b))) {
            Write-Host "  Scoop 已就绪  $id  $($b.Version)"
        }
        if (Find-Installed $b) { Write-Host "  已就绪  $id  $($b.Version)" }
        elseif (Test-Path -LiteralPath $b.Dir) { Write-Host "  需检查  $id  目录不完整" }
    }
    Write-Host '  本地对话无需预装开发环境。选择 4 即可开始。'
}

function Invoke-ModuleManage {
    $list = @()
    foreach ($name in 'llama','qwen','claude','codex','node','switch','scoopcore','pi','omp','dsh') {
        if ($name -in 'switch','dsh' -and $platform -ne 'win-x64') { continue }
        $b = Get-Bundle $name
        if (Find-Installed $b) { $list += $b }
    }
    if (!$list.Count) { Write-Host '没有本版本安装的独立组件。系统工具不在此列。'; return }
    $i = Select-MenuItem @($list | ForEach-Object { "$($_.Id)  $($_.Version)" }) '选择需要移除的组件'
    if ($i -lt 0) { return }
    $b = $list[$i]
    $dir = Get-Item -LiteralPath $b.Dir -Force
    if ($dir.Parent.FullName -ne [IO.Path]::GetFullPath($storeRoot) -or
        ($dir.Attributes -band [IO.FileAttributes]::ReparsePoint)) { throw '目录异常，未移除。' }
    Write-Host "将移除此组件及其目录内全部文件  $($dir.FullName)"
    if ($preview -or (Read-Choice '输入 REMOVE 确认') -cne 'REMOVE') { return }
    Remove-Item -LiteralPath $dir.FullName -Recurse -Force
    Write-Host '组件已移除。'
}

function Invoke-ModuleQuick {
    Write-Host '  第一步  选择你想完成的事' -ForegroundColor Cyan
    $i = Select-MenuItem @('帮我问第一句 · 本机改写群通知，无需账号','用 AI 帮我写代码 · 比较五款编程助手','用已有的 API Key 聊天 · 可查询模型','自由聊天 · 本机','日常任务示例 · 写作、学习和整理') '选择路线'
    if ($i -lt 0) { return }
    Write-Host '  第二步  检查已有组件，只补齐缺少的部分' -ForegroundColor Cyan
    switch ($i) {
        0 { Invoke-ModuleIdeas hello }
        1 { Invoke-ModuleCode }
        2 { Invoke-ModuleCloud }
        3 { Invoke-ModuleLocal }
        4 { Invoke-ModuleIdeas }
    }
}

# Scoop runs in a separate process with its own root, config, global directory and cache.
$scoopHome = Join-Path $env:LOCALAPPDATA 'startAIonetap\scoop'
$scoopTools = [ordered]@{switch='CC Switch CLI';codex='Codex CLI';claude='Claude Code';node='Node.js';pi='Pi';omp='Oh My Pi';dsh='DeepSeek Harness'}
if ($platform -ne 'win-x64') { $scoopTools.Remove('switch'); $scoopTools.Remove('dsh') }

function Get-ScoopBundle($Bundle) {
    $copy = $Bundle.Clone()
    $copy.Dir = Join-Path $scoopHome "apps\startai-$($copy.Id)\$($copy.Version)"
    return $copy
}

function Invoke-PrivateScoop($Engine,[string[]]$Arguments) {
    $saved = @{}
    $settings = @{
        SCOOP=$scoopHome
        SCOOP_GLOBAL=(Join-Path $scoopHome 'global')
        SCOOP_CACHE=(Join-Path $scoopHome 'cache')
        XDG_CONFIG_HOME=(Join-Path $scoopHome 'config')
    }
    try {
        foreach ($key in $settings.Keys) {
            $saved[$key] = [Environment]::GetEnvironmentVariable($key)
            [Environment]::SetEnvironmentVariable($key,$settings[$key])
        }
        $config = Join-Path $settings.XDG_CONFIG_HOME 'scoop'
        $null = New-Item -ItemType Directory -Force -Path $config
        foreach ($folder in 'shims','buckets','apps','cache') {
            $null = New-Item -ItemType Directory -Force -Path (Join-Path $scoopHome $folder)
        }
        $cfg = @{aria2_enabled=$false; no_junction=$true; last_update=[DateTime]::Now.ToString('o')}
        [IO.File]::WriteAllText((Join-Path $config 'config.json'),($cfg | ConvertTo-Json))
        $ps = Join-Path $env:SystemRoot 'System32\WindowsPowerShell\v1.0\powershell.exe'
        & $ps -NoLogo -NoProfile -NonInteractive -ExecutionPolicy RemoteSigned -File $Engine @Arguments | Out-Host
        if ($LASTEXITCODE -ne 0) { throw "Scoop 操作失败，退出码 $LASTEXITCODE。" }
    } finally {
        foreach ($key in $saved.Keys) { [Environment]::SetEnvironmentVariable($key,$saved[$key]) }
    }
}

function Install-ScoopPackage($Engine,$Bundle) {
    # Feed Scoop only a local file. The built-in tar handles both npm tarballs and zip files.
    $temp = Join-Path $scoopHome ([guid]::NewGuid().ToString('N'))
    $null = New-Item -ItemType Directory -Path $temp -Force
    try {
        $file = Join-Path $temp 'bundle.bin'
        Receive-Archive $Bundle $file
        $hash = $Bundle.Hash
        if ($hash.Length -eq 128) { $hash = "sha512:$hash" }
        $manifest = @{
            version=$Bundle.Version
            description=$scoopTools[$Bundle.Id]
            url=([uri]::new($file)).AbsoluteUri
            hash=$hash
            installer=@{script=@(
                '& "$env:SystemRoot\System32\tar.exe" -xf "$dir\bundle.bin" -C $dir'
                'if ($LASTEXITCODE -ne 0) { throw "tar extraction failed" }'
                'Remove-Item -LiteralPath "$dir\bundle.bin"'
            )}
        }
        if ($Bundle.Id -eq 'omp') {
            $manifest.installer.script = @('Rename-Item -LiteralPath "$dir\bundle.bin" -NewName "omp.exe"')
        }
        $path = Join-Path $temp "startai-$($Bundle.Id).json"
        [IO.File]::WriteAllText($path,($manifest | ConvertTo-Json -Depth 5))
        Invoke-PrivateScoop $Engine @('install','--no-update-scoop','--independent','--no-cache',$path)
        $exe = Get-ChildItem -LiteralPath $Bundle.Dir -Filter $Bundle.File -File -Recurse | Select-Object -First 1
        if (!$exe -or !(Test-Path -LiteralPath (Join-Path $Bundle.Dir 'scoop-install.json'))) { throw 'Scoop 未完成安装，请在包管理菜单检查。' }
        $relative = $exe.FullName.Substring($Bundle.Dir.Length+1)
        [IO.File]::WriteAllLines((Join-Path $Bundle.Dir '.startai'),[string[]]@($Bundle.Hash,$relative))
        Write-Host "  已就绪  $($exe.FullName)" -ForegroundColor Green
    } finally { Remove-Item -LiteralPath $temp -Recurse -Force }
}

function Invoke-ModuleScoop {
    if ($platform -eq 'unsupported') { throw '当前平台不支持 Scoop。' }
    $core = Get-Bundle 'scoopcore'
    $engine = Find-Installed $core
    Write-Host "  Scoop  $($core.Version)  ·  独立目录  $scoopHome"
    if ($engine) { Write-Host '  核心已安装' }
    else { Write-Host "  首次操作需核心  约 $($core.Size) MB  ·  $(Get-SourceLabel $core)" }
    Write-Host '  不更改系统 PATH 或已有 Scoop。安装后可在模块 1、5、6 直接使用。'
    $names = @($scoopTools.Keys)
    $labels = foreach ($id in $names) {
        $b = Get-ScoopBundle (Get-Bundle $id)
        $state = if (Find-Installed $b) { '已安装' }
            elseif (Test-Path -LiteralPath (Split-Path $b.Dir)) { '需检查或移除旧版' }
            else { "约 $($b.Size) MB  ·  $(Get-SourceLabel $b)" }
        "$($scoopTools[$id])  $($b.Version)  ·  $state"
    }
    if ($env:STARTAI_SCOOP_APP -eq 'status') { $labels | ForEach-Object { Write-Host "  $_" }; return }
    if ($env:STARTAI_SCOOP_APP) {
        $i = [array]::IndexOf($names,$env:STARTAI_SCOOP_APP)
        if ($i -lt 0) { throw '不支持此 Scoop 包。' }
        Write-Host "  $($labels[$i])"
    } elseif ($preview) { $labels | ForEach-Object { Write-Host "  $_" }; return }
    else { $i = Select-MenuItem $labels '选择要安装或移除的工具' }
    if ($i -lt 0 -or $preview) { return }
    $id = $names[$i]
    $original = Get-Bundle $id
    $b = Get-ScoopBundle $original
    $folder = Split-Path $b.Dir
    foreach ($entry in @($scoopHome,(Join-Path $scoopHome 'apps'),$folder)) {
        if ((Test-Path -LiteralPath $entry) -and
            ((Get-Item -LiteralPath $entry -Force).Attributes -band [IO.FileAttributes]::ReparsePoint)) {
            throw "Scoop 目录为链接，已停止操作  $entry"
        }
    }
    $remove = Test-Path -LiteralPath $folder
    if ($remove) {
        $dir = Get-Item -LiteralPath $folder -Force
        if (($dir.Attributes -band [IO.FileAttributes]::ReparsePoint) -or
            !(Get-ChildItem -LiteralPath $folder -Directory | Where-Object { Test-Path -LiteralPath (Join-Path $_.FullName 'scoop-manifest.json') })) {
            throw "目录不完整，请检查 $folder"
        }
        Write-Host "  将由 Scoop 移除此包的全部版本  $folder"
        if ((Read-Choice '输入 REMOVE 确认') -cne 'REMOVE') { return }
    } else {
        $free = [IO.DriveInfo]::new([IO.Path]::GetPathRoot($scoopHome)).AvailableFreeSpace
        if ($free -lt (($b.Size * 5 + 100) * 1MB)) { throw '空间不足，请为下载和解压预留空间。' }
        if (Find-Installed $original) { Write-Host '  已有独立安装版本。Scoop 会另装一份并优先使用。' }
        if ((Read-Choice '用独立 Scoop 安装所选工具？[y/N]') -ne 'y') { return }
    }
    if (!$engine) { Install-Bundle $core; $engine = Find-Installed $core }
    if (!$engine) { throw 'Scoop 核心不可用。' }
    if ($remove) {
        Invoke-PrivateScoop $engine @('uninstall',"startai-$id")
        if (Test-Path -LiteralPath $b.Dir) { throw 'Scoop 未完成移除。' }
        Write-Host '  包已移除。'
    } else {
        Install-ScoopPackage $engine $b
    }
}

function Invoke-ModuleIdeas ([string]$Preset) {
    $rows = @'
hello|帮我问第一句|请把这句话改成一条礼貌的群通知，保留时间和地点：周五下午三点在二楼会议室开会，记得带笔记本。|改成一句话，语气轻松一点。
thanks|写一条感谢短信|同事小林昨天帮我修好了电脑，请帮我写一条简短、自然的感谢短信。|语气再轻松一点。
plan|整理待办清单|请把这段话整理成一份三项购物清单，每行一项：要买两盒牛奶、六个鸡蛋和三个苹果。|再加上一袋面包。
explain|用大白话学知识|请用小学生听得懂的话解释为什么雨后会出现彩虹，最多三句话。|请再用一个生活中的例子解释。
translate|翻译一封短邮件|请把这句中文翻译成礼貌、自然的英文邮件：谢谢你的邀请，我下周三上午有空，请问在哪里见面？|再给我一个更简短的版本。
trip|准备出门物品|明天有小雨，我要步行去公园野餐。请列出五件最该带的物品，并简短说明理由。|如果改成晴天，需要换掉什么？
'@ -split '\r?\n'
    if (!$Preset) { $Preset = $env:STARTAI_STARTER }
    if ($Preset) {
        $row = $rows | Where-Object { ($_ -split '\|')[0] -ceq $Preset } | Select-Object -First 1
        if (!$row) { throw '未找到这个示例。' }
    } else {
        $i = Select-MenuItem @($rows | ForEach-Object { ($_ -split '\|')[1] }) '选一个本机示例'
        if ($i -lt 0) { return }
        $row = $rows[$i]
    }
    $id,$title,$question,$follow = $row -split '\|'
    Write-Host "  $title  ·  本机示范，不调用收费接口"
    Write-Host "  将自动提问  $question"
    Write-Host "  可以追问  $follow"
    Invoke-ModuleLocal $question
}

$startup = $env:STARTAI_RUN # route by id
if ($startup) {
    try {
        switch ($startup) {
        'switch' { Invoke-ModuleSwitch }
        'providers' { Invoke-ModuleProviders }
        'mirrors' { Invoke-ModuleMirrors }
        'local' { Invoke-ModuleLocal }
        'code' { Invoke-ModuleCode }
        'cloud' { Invoke-ModuleCloud }
        'doctor' { Invoke-ModuleDoctor }
        'manage' { Invoke-ModuleManage }
        'quick' { Invoke-ModuleQuick }
        'scoop' { Invoke-ModuleScoop }
        'ideas' { Invoke-ModuleIdeas }
            default { Write-Host '未知模块，请检查 STARTAI_RUN。' }
        }
    } catch { throw $_.Exception.Message }
    return
}
$menu = @'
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
'@
while ($true) {
    Write-Host ''
    Write-Host '  startAIonetap  /  2.6' -ForegroundColor Cyan
    if ($preview) { Write-Host '  预览模式 · 不下载、不写配置、不打开浏览器' -ForegroundColor Yellow }
    Write-Host $menu
    Write-Host '  0  退出'
    try {
        $choice = Read-Choice '输入编号，回车运行 9'
        if (!$choice) { $choice = '9' }
        if ($choice -eq '0') { return }
        switch ($choice) {
            '1' { Invoke-ModuleSwitch }
            '2' { Invoke-ModuleProviders }
            '3' { Invoke-ModuleMirrors }
            '4' { Invoke-ModuleLocal }
            '5' { Invoke-ModuleCode }
            '6' { Invoke-ModuleCloud }
            '7' { Invoke-ModuleDoctor }
            '8' { Invoke-ModuleManage }
            '9' { Invoke-ModuleQuick }
            '10' { Invoke-ModuleScoop }
            '11' { Invoke-ModuleIdeas }
            default { Write-Host '请输入菜单编号。' }
        }
    } catch [System.OperationCanceledException] { return }
    catch { Write-Host $_.Exception.Message -ForegroundColor Yellow }
}
}
