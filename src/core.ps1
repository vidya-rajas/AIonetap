# startAIonetap | Windows PowerShell 5.1 and PowerShell 7
& {
$ErrorActionPreference = 'Stop'
$preview = $env:STARTAI_PREVIEW -eq '1'
$catalog = @'
@@CATALOG@@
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
