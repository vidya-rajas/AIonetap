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
