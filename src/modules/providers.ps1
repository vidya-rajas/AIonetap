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
