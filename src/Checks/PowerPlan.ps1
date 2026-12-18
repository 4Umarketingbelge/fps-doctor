function Test-FpsCheckPowerPlan {
    param($Sys)
    if (-not $Sys.PowerPlan) { return }
    switch (Get-FpsPowerPlanKind $Sys.PowerPlan) {
        'Saver'    { New-FpsFinding -Id 'power' -Severity Bad -Key 'power.saver' -Weight 70 -Tip 'power' }
        'Balanced' { New-FpsFinding -Id 'power' -Severity Warn -Key 'power.balanced' -Weight 15 -Tip 'power' }
        'High'     { New-FpsFinding -Id 'power' -Severity Ok -Key 'power.ok' -FormatArgs $Sys.PowerPlan.Name }
    }
}
