function New-TestGpu($Name, $Vram = 8) {
    $v = Get-FpsGpuVendor $Name
    [pscustomobject]@{ Name = $Name; Vendor = $v; VramGB = $Vram; IsIntegrated = [bool](Test-FpsIntegratedGpu $Name $v); IsVirtual = [bool](Test-FpsVirtualGpu $Name) }
}

It 'GPU vendor and integrated detection' {
    $cases = @(
        ,@('Radeon RX 570 Series', 'AMD', $false)
        ,@('AMD Radeon(TM) Graphics', 'AMD', $true)
        ,@('AMD Radeon(TM) Vega 8 Graphics', 'AMD', $true)
        ,@('AMD Radeon 780M', 'AMD', $true)
        ,@('NVIDIA GeForce RTX 3060', 'NVIDIA', $false)
        ,@('Intel(R) UHD Graphics 630', 'Intel', $true)
        ,@('Intel(R) Iris(R) Xe Graphics', 'Intel', $true)
        ,@('Intel(R) Arc(TM) A770 Graphics', 'Intel', $false)
        ,@('Intel(R) Arc(TM) Graphics', 'Intel', $true)
    )
    foreach ($c in $cases) {
        Assert-Equal $c[1] (Get-FpsGpuVendor $c[0]) $c[0]
        Assert-Equal $c[2] ([bool](Test-FpsIntegratedGpu $c[0] $c[1])) $c[0]
    }
}

It 'primary GPU prefers discrete over integrated and ignores virtual adapters' {
    $gpus = @((New-TestGpu 'Intel(R) UHD Graphics 630' 1), (New-TestGpu 'Microsoft Basic Display Adapter' 0), (New-TestGpu 'NVIDIA GeForce GTX 1650' 4))
    Assert-Equal 'NVIDIA GeForce GTX 1650' (Select-FpsPrimaryGpu $gpus).Name
    $onlyIgpu = @((New-TestGpu 'Parsec Virtual Display Adapter' 0), (New-TestGpu 'AMD Radeon(TM) Graphics' 2))
    Assert-Equal 'AMD Radeon(TM) Graphics' (Select-FpsPrimaryGpu $onlyIgpu).Name
}

It 'power plan kind is detected by GUID regardless of language' {
    Assert-Equal 'Balanced' (Get-FpsPowerPlanKind ([pscustomobject]@{ Guid = '381b4222-f694-41f0-9685-ff5bb260df2e'; Name = 'Сбалансированная' }))
    Assert-Equal 'Saver' (Get-FpsPowerPlanKind ([pscustomobject]@{ Guid = 'A1841308-3541-4FAB-BC81-F71556F20B4A'; Name = 'x' }))
    Assert-Equal 'High' (Get-FpsPowerPlanKind ([pscustomobject]@{ Guid = 'e9a42b02-d5df-448d-aa00-03f14749eb61'; Name = 'Ultimate' }))
    Assert-Equal 'High' (Get-FpsPowerPlanKind ([pscustomobject]@{ Guid = '9897998c-92de-4669-853f-b7cd3ecb2790'; Name = 'AMD Ryzen Balanced' }))
    Assert-Equal 'Unknown' (Get-FpsPowerPlanKind ([pscustomobject]@{ Guid = '11111111-1111-1111-1111-111111111111'; Name = 'My plan' }))
    Assert-Equal 'Unknown' (Get-FpsPowerPlanKind $null)
}

It 'VRAM registry value is read from QWORD and binary forms' {
    Assert-Equal 8589934592 (ConvertTo-FpsNumber ([long]8589934592))
    Assert-Equal 4294967296 (ConvertTo-FpsNumber ([BitConverter]::GetBytes([uint64]4294967296)))
    Assert-Equal 2147483648 (ConvertTo-FpsNumber ([BitConverter]::GetBytes([uint32]2147483648)))
}

It 'CPU tiers' {
    Assert-Equal 2 (Get-FpsCpuTier 'AMD Ryzen 5 1500X Quad-Core Processor')
    Assert-Equal 3 (Get-FpsCpuTier 'AMD Ryzen 5 3600 6-Core Processor')
    Assert-Equal 5 (Get-FpsCpuTier 'AMD Ryzen 7 5800X3D 8-Core Processor')
    Assert-Equal 3 (Get-FpsCpuTier 'Intel(R) Core(TM) i5-9400F CPU @ 2.90GHz')
    Assert-Equal 5 (Get-FpsCpuTier 'Intel(R) Core(TM) i7-13700K')
    Assert-Equal 2 (Get-FpsCpuTier 'Intel(R) Core(TM) i5-4460  CPU @ 3.20GHz')
    Assert-Equal 1 (Get-FpsCpuTier 'Intel(R) Pentium(R) Gold G5400')
    Assert-Equal $null (Get-FpsCpuTier 'Some Future CPU')
}

It 'GPU tiers' {
    Assert-Equal 2 (Get-FpsGpuTier (New-TestGpu 'Radeon RX 570 Series'))
    Assert-Equal 3 (Get-FpsGpuTier (New-TestGpu 'AMD Radeon RX 5700 XT'))
    Assert-Equal 5 (Get-FpsGpuTier (New-TestGpu 'NVIDIA GeForce RTX 4090'))
    Assert-Equal 4 (Get-FpsGpuTier (New-TestGpu 'NVIDIA GeForce RTX 3060 Ti'))
    Assert-Equal 2 (Get-FpsGpuTier (New-TestGpu 'NVIDIA GeForce GTX 1060 6GB'))
    Assert-Equal 3 (Get-FpsGpuTier (New-TestGpu 'NVIDIA GeForce GTX 1660 SUPER'))
    Assert-Equal 0 (Get-FpsGpuTier (New-TestGpu 'AMD Radeon(TM) Graphics'))
    Assert-Equal $null (Get-FpsGpuTier (New-TestGpu 'Matrox G200'))
}

It 'Get-FpsSystemInfo runs on this machine without throwing' {
    $sys = Get-FpsSystemInfo
    Assert-True ($null -ne $sys) 'no object'
    Assert-True ($sys.PSObject.Properties.Name -contains 'PrimaryGpu') 'missing PrimaryGpu'
}
