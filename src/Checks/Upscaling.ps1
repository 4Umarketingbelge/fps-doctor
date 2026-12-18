function Test-FpsCheckUpscaling {
    param($Sys)
    $gpu = $Sys.PrimaryGpu
    if (-not $gpu -or $gpu.IsVirtual) { return }
    if ($gpu.Vendor -eq 'NVIDIA' -and $gpu.Name -match 'RTX') { $key = 'upscale.dlss' }
    elseif ($gpu.Vendor -eq 'Intel' -and $gpu.Name -match '\bArc\b' -and -not $gpu.IsIntegrated) { $key = 'upscale.xess' }
    elseif ($gpu.Vendor -eq 'AMD') { $key = 'upscale.fsr.amd' }
    else { $key = 'upscale.fsr' }
    New-FpsFinding -Id 'upscaling' -Severity Info -Key $key -Weight 10 -Tip 'upscaling'
}
