function Test-FpsCheckStartup {
    param($Sys)
    if ($null -eq $Sys.StartupCount) { return }
    if ($Sys.StartupCount -gt 12) { New-FpsFinding -Id 'startup' -Severity Warn -Key 'startup.many' -FormatArgs $Sys.StartupCount -Weight 20 -Tip 'startup' }
    else { New-FpsFinding -Id 'startup' -Severity Ok -Key 'startup.ok' -FormatArgs $Sys.StartupCount }
}
