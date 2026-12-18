function Test-FpsCheckDisk {
    param($Sys)
    $d = $Sys.SystemDrive
    if (-not $d -or -not $d.SizeGB) { return }
    $pct = [math]::Round(100 * $d.FreeGB / $d.SizeGB)
    if ($pct -lt 5) { New-FpsFinding -Id 'disk.space' -Severity Bad -Key 'disk.critical' -FormatArgs $d.Letter.TrimEnd(":"), $d.FreeGB, $pct -Weight 60 -Tip 'disk-space' }
    elseif ($pct -lt 10) { New-FpsFinding -Id 'disk.space' -Severity Warn -Key 'disk.low' -FormatArgs $d.Letter.TrimEnd(":"), $d.FreeGB, $pct -Weight 30 -Tip 'disk-space' }
    else { New-FpsFinding -Id 'disk.space' -Severity Ok -Key 'disk.ok' -FormatArgs $d.Letter.TrimEnd(":"), $d.FreeGB, $pct }

    if ($d.MediaType -eq 'HDD') { New-FpsFinding -Id 'disk.hdd' -Severity Warn -Key 'disk.hdd' -Weight 35 -Tip 'ssd' }
}
