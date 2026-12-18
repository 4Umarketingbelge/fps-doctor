function Test-FpsCheckGameMode {
    param($Sys)
    if ($null -eq $Sys.GameMode) { return }
    if ($Sys.GameMode) { New-FpsFinding -Id 'gamemode' -Severity Ok -Key 'gamemode.ok' }
    else { New-FpsFinding -Id 'gamemode' -Severity Warn -Key 'gamemode.off' -Weight 25 -Tip 'gamemode' }
}
