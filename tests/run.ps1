# Dependency-free test runner. Usage: powershell -File tests/run.ps1   (or pwsh)
$ErrorActionPreference = 'Stop'
$RepoRoot = Split-Path -Parent $PSScriptRoot
. (Join-Path $RepoRoot 'src\load.ps1')

$script:TestPass = 0
$script:TestFail = New-Object System.Collections.ArrayList

function It {
    param([string]$Name, [scriptblock]$Body)
    try {
        & $Body
        $script:TestPass++
        Write-Host "  ok   $Name" -ForegroundColor Green
    } catch {
        [void]$script:TestFail.Add("$Name :: $($_.Exception.Message)")
        Write-Host "  FAIL $Name :: $($_.Exception.Message)" -ForegroundColor Red
    }
}

function Assert-Equal {
    param($Expected, $Actual, [string]$Message = '')
    if (-not ($Expected -eq $Actual)) { throw "expected [$Expected] but got [$Actual] $Message" }
}

function Assert-True {
    param($Condition, [string]$Message = 'condition was false')
    if (-not $Condition) { throw $Message }
}

# Builds a fake $Sys; pass a hashtable to override fields.
function New-TestSys {
    param([hashtable]$Override = @{})
    $sys = [ordered]@{
        Now          = [datetime]'2026-12-18'
        Os           = [pscustomobject]@{ Caption = 'Microsoft Windows 10 Pro'; Build = 19045 }
        Cpu          = [pscustomobject]@{ Name = 'AMD Ryzen 5 1500X Quad-Core Processor'; Cores = 4; Threads = 8 }
        Gpus         = @()
        PrimaryGpu   = [pscustomobject]@{ Name = 'Radeon RX 570 Series'; Vendor = 'AMD'; VramGB = 4; DriverVersion = '31.0.21927.6001'; DriverDate = [datetime]'2026-06-01'; IsIntegrated = $false; IsVirtual = $false }
        RamGB        = 16
        RamSticks    = 2
        SystemDrive  = [pscustomobject]@{ Letter = 'C:'; SizeGB = 500; FreeGB = 200; MediaType = 'SSD' }
        PowerPlan    = [pscustomobject]@{ Guid = '8c5e7fda-e8bf-4a96-9a85-a6e23a8c635c'; Name = 'High performance' }
        GameMode     = $true
        Hags         = $null
        StartupCount = 5
        Displays     = @([pscustomobject]@{ Name = '\\.\DISPLAY1'; Width = 1920; Height = 1080; CurrentHz = 60; MaxHz = 60 })
    }
    $sys.Gpus = @($sys.PrimaryGpu)
    foreach ($k in $Override.Keys) { $sys[$k] = $Override[$k] }
    [pscustomobject]$sys
}

# A $Sys where every section is unknown.
function New-NullSys {
    [pscustomobject]@{
        Now = [datetime]'2026-12-18'; Os = $null; Cpu = $null; Gpus = @(); PrimaryGpu = $null
        RamGB = $null; RamSticks = $null; SystemDrive = $null; PowerPlan = $null
        GameMode = $null; Hags = $null; StartupCount = $null; Displays = @()
    }
}

Get-ChildItem -Path $PSScriptRoot -Filter '*.Tests.ps1' | Sort-Object Name | ForEach-Object {
    Write-Host $_.Name -ForegroundColor Cyan
    . $_.FullName
}

Write-Host ''
if ($script:TestFail.Count -gt 0) {
    Write-Host "$($script:TestPass) passed, $($script:TestFail.Count) failed" -ForegroundColor Red
    exit 1
}
Write-Host "$($script:TestPass) passed" -ForegroundColor Green
exit 0
