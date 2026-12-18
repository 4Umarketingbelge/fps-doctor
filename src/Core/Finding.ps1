function New-FpsFinding {
    param(
        [Parameter(Mandatory)][string]$Id,
        [Parameter(Mandatory)][ValidateSet('Bad', 'Warn', 'Info', 'Ok')][string]$Severity,
        [Parameter(Mandatory)][string]$Key,
        [object[]]$FormatArgs = @(),
        [int]$Weight = 0,
        [string]$Tip
    )
    [pscustomobject]@{
        Id         = $Id
        Severity   = $Severity
        Key        = $Key
        FormatArgs = $FormatArgs
        Weight     = $Weight
        Tip        = $Tip
    }
}

function Get-FpsFindingTitle { param($Finding) Get-FpsText -Key "$($Finding.Key).title" -FormatArgs $Finding.FormatArgs }

function Get-FpsFindingFix {
    param($Finding)
    if (-not (Test-FpsTextExists "$($Finding.Key).fix")) { return $null }
    Get-FpsText -Key "$($Finding.Key).fix" -FormatArgs $Finding.FormatArgs
}

function Get-FpsTipUrl {
    param($Finding)
    if (-not $Finding.Tip) { return $null }
    "$script:FpsRepoUrl/blob/main/docs/TIPS.md#$($Finding.Tip)"
}
