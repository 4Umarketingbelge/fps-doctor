function Test-FpsCheckRam {
    param($Sys)
    if (-not $Sys.RamGB) { return }
    $gb = $Sys.RamGB
    if ($gb -lt 8) { New-FpsFinding -Id 'ram.size' -Severity Bad -Key 'ram.critical' -FormatArgs $gb -Weight 90 -Tip 'ram' }
    elseif ($gb -lt 15) { New-FpsFinding -Id 'ram.size' -Severity Warn -Key 'ram.low' -FormatArgs $gb -Weight 40 -Tip 'ram' }

    if ($Sys.RamSticks -eq 1) {
        New-FpsFinding -Id 'ram.channels' -Severity Warn -Key 'ram.single' -FormatArgs $gb -Weight 55 -Tip 'dual-channel'
    } elseif ($gb -ge 15 -and $Sys.RamSticks) {
        New-FpsFinding -Id 'ram.size' -Severity Ok -Key 'ram.ok' -FormatArgs $gb, $Sys.RamSticks
    }
}
