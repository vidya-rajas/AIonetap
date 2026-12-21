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
