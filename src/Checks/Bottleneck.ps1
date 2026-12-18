function Test-FpsCheckBottleneck {
    param($Sys)
    $gpu = $Sys.PrimaryGpu
    if (-not $gpu -or $gpu.IsVirtual) { return }
    if ($gpu.IsIntegrated) {
        New-FpsFinding -Id 'bottleneck' -Severity Warn -Key 'igpu.only' -FormatArgs $gpu.Name -Weight 85 -Tip 'integrated'
        return
    }
    if (-not $Sys.Cpu) { return }
    $cpuTier = Get-FpsCpuTier $Sys.Cpu.Name
    $gpuTier = Get-FpsGpuTier $gpu
    if ($null -eq $cpuTier -or $null -eq $gpuTier) { return }
    if ($cpuTier -lt $gpuTier - 1) { New-FpsFinding -Id 'bottleneck' -Severity Warn -Key 'bottleneck.cpu' -Weight 75 -Tip 'bottleneck' }
    elseif ($gpuTier -lt $cpuTier - 1) { New-FpsFinding -Id 'bottleneck' -Severity Warn -Key 'bottleneck.gpu' -Weight 45 -Tip 'bottleneck' }
    else { New-FpsFinding -Id 'bottleneck' -Severity Ok -Key 'bottleneck.balanced' }
}
