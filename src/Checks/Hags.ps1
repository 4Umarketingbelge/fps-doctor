function Test-FpsCheckHags {
    param($Sys)
    if ($null -eq $Sys.Hags) { return }  # not supported or never configured
    if ($Sys.Hags) { New-FpsFinding -Id 'hags' -Severity Ok -Key 'hags.on' }
    else { New-FpsFinding -Id 'hags' -Severity Info -Key 'hags.off' -Tip 'hags' }
}
