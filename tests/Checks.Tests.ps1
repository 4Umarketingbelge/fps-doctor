function Get-Ids($Findings, $Severity) { @($Findings | Where-Object { $_.Severity -eq $Severity } | ForEach-Object Key) }

It 'all checks are silent (no errors) when nothing is known' {
    $f = @(Invoke-FpsChecks -Sys (New-NullSys))
    $errors = @($f | Where-Object { $_.Key -eq 'check.failed' })
    Assert-Equal 0 $errors.Count (($errors | ForEach-Object { $_.FormatArgs -join ': ' }) -join '; ')
}

It 'a healthy PC has no Bad findings' {
    $f = @(Invoke-FpsChecks -Sys (New-TestSys))
    Assert-Equal 0 (Get-Ids $f 'Bad').Count
}

It 'driver age threshold is 12 months' {
    $g = (New-TestSys).PrimaryGpu.PSObject.Copy(); $g.DriverDate = [datetime]'2025-12-01'
    Assert-Equal 'driver.old' (Test-FpsCheckDriver (New-TestSys @{ PrimaryGpu = $g })).Key
    $g.DriverDate = [datetime]'2026-02-01'
    Assert-Equal 'driver.ok' (Test-FpsCheckDriver (New-TestSys @{ PrimaryGpu = $g })).Key
}

It 'power plan severities' {
    $p = { param($guid) New-TestSys @{ PowerPlan = [pscustomobject]@{ Guid = $guid; Name = 'x' } } }
    Assert-Equal 'Bad' (Test-FpsCheckPowerPlan (& $p 'a1841308-3541-4fab-bc81-f71556f20b4a')).Severity
    Assert-Equal 'Warn' (Test-FpsCheckPowerPlan (& $p '381b4222-f694-41f0-9685-ff5bb260df2e')).Severity
    Assert-Equal 'Ok' (Test-FpsCheckPowerPlan (& $p '8c5e7fda-e8bf-4a96-9a85-a6e23a8c635c')).Severity
    Assert-Equal $null (Test-FpsCheckPowerPlan (& $p '11111111-1111-1111-1111-111111111111'))
}

It 'game mode off is a warning' {
    Assert-Equal 'gamemode.off' (Test-FpsCheckGameMode (New-TestSys @{ GameMode = $false })).Key
}

It 'RAM thresholds and single channel' {
    Assert-Equal 'ram.critical' (@(Test-FpsCheckRam (New-TestSys @{ RamGB = 6; RamSticks = 2 }))[0].Key)
    Assert-Equal 'ram.low' (@(Test-FpsCheckRam (New-TestSys @{ RamGB = 8; RamSticks = 2 }))[0].Key)
    Assert-Equal 'ram.ok' (@(Test-FpsCheckRam (New-TestSys @{ RamGB = 16; RamSticks = 2 }))[0].Key)
    $single = @(Test-FpsCheckRam (New-TestSys @{ RamGB = 16; RamSticks = 1 }))
    Assert-Equal 1 $single.Count
    Assert-Equal 'ram.single' $single[0].Key
}

It 'disk space thresholds and HDD' {
    $d = { param($free, $media) New-TestSys @{ SystemDrive = [pscustomobject]@{ Letter = 'C:'; SizeGB = 100; FreeGB = $free; MediaType = $media } } }
    Assert-Equal 'disk.critical' (@(Test-FpsCheckDisk (& $d 4 'SSD'))[0].Key)
    Assert-Equal 'disk.low' (@(Test-FpsCheckDisk (& $d 9 'SSD'))[0].Key)
    Assert-Equal 'disk.ok' (@(Test-FpsCheckDisk (& $d 10 'SSD'))[0].Key)
    Assert-Equal 'disk.hdd' (@(Test-FpsCheckDisk (& $d 50 'HDD'))[1].Key)
}

It 'VRAM thresholds' {
    $v = { param($gb) $g = (New-TestSys).PrimaryGpu.PSObject.Copy(); $g.VramGB = $gb; New-TestSys @{ PrimaryGpu = $g } }
    Assert-Equal 'Bad' (Test-FpsCheckVram (& $v 2)).Severity
    Assert-Equal 'Warn' (Test-FpsCheckVram (& $v 4)).Severity
    Assert-Equal $null (Test-FpsCheckVram (& $v 6))
}

It 'upscaling advice matches the vendor' {
    $u = { param($name, $vendor) New-TestSys @{ PrimaryGpu = [pscustomobject]@{ Name = $name; Vendor = $vendor; IsIntegrated = $false; IsVirtual = $false } } }
    Assert-Equal 'upscale.dlss' (Test-FpsCheckUpscaling (& $u 'NVIDIA GeForce RTX 3060' 'NVIDIA')).Key
    Assert-Equal 'upscale.fsr' (Test-FpsCheckUpscaling (& $u 'NVIDIA GeForce GTX 1060' 'NVIDIA')).Key
    Assert-Equal 'upscale.fsr.amd' (Test-FpsCheckUpscaling (& $u 'Radeon RX 570 Series' 'AMD')).Key
    Assert-Equal 'upscale.xess' (Test-FpsCheckUpscaling (& $u 'Intel(R) Arc(TM) A770 Graphics' 'Intel')).Key
}

It 'startup threshold is more than 12' {
    Assert-Equal 'startup.ok' (Test-FpsCheckStartup (New-TestSys @{ StartupCount = 12 })).Key
    Assert-Equal 'startup.many' (Test-FpsCheckStartup (New-TestSys @{ StartupCount = 13 })).Key
}

It 'monitor below its max refresh rate is flagged; 59 vs 60 Hz is not' {
    $m = { param($cur, $max) New-TestSys @{ Displays = @([pscustomobject]@{ Name = 'D1'; Width = 1920; Height = 1080; CurrentHz = $cur; MaxHz = $max }) } }
    $f = Test-FpsCheckDisplay (& $m 60 144)
    Assert-Equal 'display.hz' $f.Key
    Assert-Equal '144' "$($f.FormatArgs[1])"
    Assert-Equal $null (Test-FpsCheckDisplay (& $m 59 60))
    Assert-Equal 'display.ok' (Test-FpsCheckDisplay (& $m 144 144)).Key
}

It 'bottleneck: balanced for Ryzen 5 1500X + RX 570' {
    Assert-Equal 'bottleneck.balanced' (Test-FpsCheckBottleneck (New-TestSys)).Key
}

It 'bottleneck: old CPU with fast GPU is a CPU bottleneck' {
    $g = [pscustomobject]@{ Name = 'NVIDIA GeForce RTX 4070'; Vendor = 'NVIDIA'; IsIntegrated = $false; IsVirtual = $false }
    Assert-Equal 'bottleneck.cpu' (Test-FpsCheckBottleneck (New-TestSys @{ PrimaryGpu = $g })).Key
}

It 'bottleneck: fast CPU with weak GPU is a GPU bottleneck' {
    $c = [pscustomobject]@{ Name = 'AMD Ryzen 7 7800X3D 8-Core Processor' }
    Assert-Equal 'bottleneck.gpu' (Test-FpsCheckBottleneck (New-TestSys @{ Cpu = $c })).Key
}

It 'integrated-only graphics gives the igpu warning' {
    $g = [pscustomobject]@{ Name = 'Intel(R) UHD Graphics 620'; Vendor = 'Intel'; IsIntegrated = $true; IsVirtual = $false }
    Assert-Equal 'igpu.only' (Test-FpsCheckBottleneck (New-TestSys @{ PrimaryGpu = $g })).Key
}
