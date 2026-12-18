function Test-FpsCheckVram {
    param($Sys)
    $gpu = $Sys.PrimaryGpu
    if (-not $gpu -or -not $gpu.VramGB -or $gpu.IsIntegrated -or $gpu.IsVirtual) { return }
    $gb = [math]::Round($gpu.VramGB)
    if ($gb -le 2) { New-FpsFinding -Id 'vram' -Severity Bad -Key 'vram.critical' -FormatArgs $gb -Weight 70 -Tip 'vram' }
    elseif ($gb -le 4) { New-FpsFinding -Id 'vram' -Severity Warn -Key 'vram.low' -FormatArgs $gb -Weight 30 -Tip 'vram' }
}
