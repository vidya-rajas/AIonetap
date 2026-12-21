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
