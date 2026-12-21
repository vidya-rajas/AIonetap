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
@@CLIENT@@
'@
    $tmp = Join-Path ([IO.Path]::GetTempPath()) (([guid]::NewGuid().ToString('N'))+'.cjs')
    try {
        [IO.File]::WriteAllText($tmp,$client,[Text.UTF8Encoding]::new($false))
        & $paths.node $tmp $endpoint
    } finally { if (Test-Path -LiteralPath $tmp) { Remove-Item -LiteralPath $tmp -Force } }
}
