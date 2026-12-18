function Test-FpsCheckDriver {
    param($Sys)
    $gpu = $Sys.PrimaryGpu
    if (-not $gpu -or -not $gpu.DriverDate -or $gpu.IsVirtual) { return }
    $months = [math]::Floor(($Sys.Now - [datetime]$gpu.DriverDate).TotalDays / 30.4)
    $site = switch ($gpu.Vendor) { 'NVIDIA' { 'nvidia.com/drivers' } 'AMD' { 'amd.com/support' } 'Intel' { 'intel.com/arc' } default { $null } }
    if (-not $site) { $site = 'your graphics card maker' }
    $date = ([datetime]$gpu.DriverDate).ToString('yyyy-MM-dd')
    if ($months -ge 12) {
        New-FpsFinding -Id 'driver' -Severity Warn -Key 'driver.old' -FormatArgs $months, $date, $site -Weight 50 -Tip 'driver'
    } else {
        New-FpsFinding -Id 'driver' -Severity Ok -Key 'driver.ok' -FormatArgs $months, $date, $site
    }
}
