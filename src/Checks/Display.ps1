function Test-FpsCheckDisplay {
    param($Sys)
    foreach ($d in @($Sys.Displays)) {
        if (-not $d -or -not $d.CurrentHz) { continue }
        if ($d.MaxHz -gt ($d.CurrentHz + 2)) {
            New-FpsFinding -Id "display.$($d.Name)" -Severity Warn -Key 'display.hz' -FormatArgs $d.CurrentHz, $d.MaxHz -Weight 80 -Tip 'refresh-rate'
        } elseif ($d.CurrentHz -gt 60) {
            New-FpsFinding -Id "display.$($d.Name)" -Severity Ok -Key 'display.ok' -FormatArgs $d.CurrentHz
        }
    }
}
