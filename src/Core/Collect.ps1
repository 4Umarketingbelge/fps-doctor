# Collects everything the checks need, once. Read-only. Any section may end up $null.

function Get-FpsGpuVendor {
    param([string]$Name)
    if ($Name -match 'NVIDIA|GeForce|Quadro|RTX|GTX') { return 'NVIDIA' }
    if ($Name -match 'AMD|Radeon|ATI ') { return 'AMD' }
    if ($Name -match 'Intel') { return 'Intel' }
    'Other'
}

function Test-FpsVirtualGpu {
    param([string]$Name)
    $Name -match 'Basic Display|Basic Render|Remote|Virtual|Parsec|Hyper-V|VMware|VirtualBox|Citrix|DisplayLink|Meta Virtual|Spacedesk|Mirage'
}

function Test-FpsIntegratedGpu {
    param([string]$Name, [string]$Vendor)
    if ($Vendor -eq 'Intel') { return ($Name -notmatch '\bArc\b') -or ($Name -match 'Arc\(TM\) Graphics$|Arc Graphics$') }
    if ($Vendor -eq 'AMD') { return $Name -match 'Radeon(\(TM\))?\s+(Vega\s+\d+\s+)?Graphics|Radeon\s+\d{3}M\b|Radeon\(TM\)\s+R\d\s+Graphics' }
    $false
}

function Select-FpsPrimaryGpu {
    param([object[]]$Gpus)
    $real = @($Gpus | Where-Object { $_ -and -not $_.IsVirtual })
    if ($real.Count -eq 0) { return ($Gpus | Select-Object -First 1) }
    $discrete = @($real | Where-Object { -not $_.IsIntegrated })
    if ($discrete.Count -gt 0) { return ($discrete | Sort-Object { [double]$_.VramGB } -Descending | Select-Object -First 1) }
    $real | Select-Object -First 1
}

function Get-FpsPowerPlanKind {
    param($Plan)
    if ($null -eq $Plan) { return 'Unknown' }
    switch ("$($Plan.Guid)".ToLowerInvariant()) {
        'a1841308-3541-4fab-bc81-f71556f20b4a' { return 'Saver' }
        '381b4222-f694-41f0-9685-ff5bb260df2e' { return 'Balanced' }
        '8c5e7fda-e8bf-4a96-9a85-a6e23a8c635c' { return 'High' }
        'e9a42b02-d5df-448d-aa00-03f14749eb61' { return 'High' }
    }
    if ($Plan.Name -match 'Ryzen|High|Ultimate|Bitsum|Высок|Максим|Gaming|Performance') { return 'High' }
    'Unknown'
}

function Invoke-FpsSafe {
    param([scriptblock]$Block)
    try { & $Block } catch { $null }
}

function ConvertTo-FpsNumber {
    param($Value)
    if ($null -eq $Value) { return $null }
    if ($Value -is [byte[]]) {
        if ($Value.Length -ge 8) { return [double][BitConverter]::ToUInt64($Value, 0) }
        if ($Value.Length -ge 4) { return [double][BitConverter]::ToUInt32($Value, 0) }
        return $null
    }
    [double]$Value
}

function Get-FpsGpuInfo {
    $vramByName = @{}
    $classKey = 'HKLM:\SYSTEM\CurrentControlSet\Control\Class\{4d36e968-e325-11ce-bfc1-08002be10318}'
    Get-ChildItem $classKey -ErrorAction SilentlyContinue | Where-Object { $_.PSChildName -match '^\d{4}$' } | ForEach-Object {
        $p = Get-ItemProperty -Path $_.PSPath -ErrorAction SilentlyContinue
        if (-not $p -or -not $p.DriverDesc) { return }
        $bytes = ConvertTo-FpsNumber $p.'HardwareInformation.qwMemorySize'
        if (-not $bytes) { $bytes = ConvertTo-FpsNumber $p.'HardwareInformation.MemorySize' }
        if ($bytes) { $vramByName[$p.DriverDesc] = $bytes }
    }

    @(Get-CimInstance Win32_VideoController -ErrorAction Stop | ForEach-Object {
            $name = "$($_.Name)".Trim()
            $vendor = Get-FpsGpuVendor $name
            $bytes = $vramByName[$name]
            if (-not $bytes -and $_.AdapterRAM) { $bytes = [double][uint32]$_.AdapterRAM }
            [pscustomobject]@{
                Name          = $name
                Vendor        = $vendor
                VramGB        = if ($bytes) { [math]::Round($bytes / 1GB, 1) } else { $null }
                DriverVersion = $_.DriverVersion
                DriverDate    = $_.DriverDate
                IsIntegrated  = [bool](Test-FpsIntegratedGpu $name $vendor)
                IsVirtual     = [bool](Test-FpsVirtualGpu $name)
            }
        })
}

function Get-FpsSystemDrive {
    $letter = $env:SystemDrive
    $ld = Get-CimInstance Win32_LogicalDisk -Filter "DeviceID='$letter'" -ErrorAction Stop
    $media = 'Unknown'
    $m = Invoke-FpsSafe {
        $part = Get-Partition -DriveLetter $letter.TrimEnd(':') -ErrorAction Stop
        $pd = Get-PhysicalDisk -ErrorAction Stop | Where-Object { "$($_.DeviceId)" -eq "$($part.DiskNumber)" } | Select-Object -First 1
        "$($pd.MediaType)"
    }
    if ($m -eq 'SSD' -or $m -eq '4') { $media = 'SSD' } elseif ($m -eq 'HDD' -or $m -eq '3') { $media = 'HDD' }
    [pscustomobject]@{
        Letter    = $letter
        SizeGB    = [math]::Round($ld.Size / 1GB)
        FreeGB    = [math]::Round($ld.FreeSpace / 1GB, 1)
        MediaType = $media
    }
}

function Get-FpsPowerPlan {
    $out = (& powercfg.exe /getactivescheme 2>$null) -join ' '
    if ($out -match '([0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12})\s*\(([^)]*)\)') {
        return [pscustomobject]@{ Guid = $Matches[1].ToLowerInvariant(); Name = $Matches[2].Trim() }
    }
    $null
}

function Get-FpsGameMode {
    $p = Get-ItemProperty 'HKCU:\Software\Microsoft\GameBar' -ErrorAction SilentlyContinue
    if ($p -and $null -ne $p.AutoGameModeEnabled) { return ($p.AutoGameModeEnabled -ne 0) }
    $true  # on by default since Windows 10 1903
}

function Get-FpsHags {
    $p = Get-ItemProperty 'HKLM:\SYSTEM\CurrentControlSet\Control\GraphicsDrivers' -ErrorAction SilentlyContinue
    if ($p -and $null -ne $p.HwSchMode) { return ($p.HwSchMode -eq 2) }
    $null
}

function Get-FpsStartupCount {
    $runKeys = @(
        @{ Run = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Run'; Approved = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\StartupApproved\Run' }
        @{ Run = 'HKLM:\Software\Microsoft\Windows\CurrentVersion\Run'; Approved = 'HKLM:\Software\Microsoft\Windows\CurrentVersion\Explorer\StartupApproved\Run' }
        @{ Run = 'HKLM:\Software\WOW6432Node\Microsoft\Windows\CurrentVersion\Run'; Approved = 'HKLM:\Software\Microsoft\Windows\CurrentVersion\Explorer\StartupApproved\Run32' }
    )
    $count = 0
    foreach ($k in $runKeys) {
        $run = Get-ItemProperty $k.Run -ErrorAction SilentlyContinue
        if (-not $run) { continue }
        $approved = Get-ItemProperty $k.Approved -ErrorAction SilentlyContinue
        foreach ($prop in $run.PSObject.Properties) {
            if ($prop.Name -like 'PS*') { continue }
            $flag = if ($approved) { $approved.($prop.Name) } else { $null }
            if ($flag -is [byte[]] -and $flag.Length -gt 0 -and ($flag[0] % 2) -eq 1) { continue }  # disabled in Task Manager
            $count++
        }
    }
    $folders = @(
        @{ Path = [Environment]::GetFolderPath('Startup'); Approved = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\StartupApproved\StartupFolder' }
        @{ Path = [Environment]::GetFolderPath('CommonStartup'); Approved = 'HKLM:\Software\Microsoft\Windows\CurrentVersion\Explorer\StartupApproved\StartupFolder' }
    )
    foreach ($f in $folders) {
        if (-not $f.Path -or -not (Test-Path $f.Path)) { continue }
        $approved = Get-ItemProperty $f.Approved -ErrorAction SilentlyContinue
        Get-ChildItem $f.Path -File -ErrorAction SilentlyContinue | Where-Object { $_.Name -ne 'desktop.ini' } | ForEach-Object {
            $flag = if ($approved) { $approved.($_.Name) } else { $null }
            if (-not ($flag -is [byte[]] -and $flag.Length -gt 0 -and ($flag[0] % 2) -eq 1)) { $count++ }
        }
    }
    $count
}

$script:FpsDisplaySource = @'
using System;
using System.Collections.Generic;
using System.Runtime.InteropServices;
public static class FpsDisplayNative {
    [StructLayout(LayoutKind.Sequential, CharSet = CharSet.Unicode)]
    public struct DISPLAY_DEVICE {
        public int cb;
        [MarshalAs(UnmanagedType.ByValTStr, SizeConst = 32)] public string DeviceName;
        [MarshalAs(UnmanagedType.ByValTStr, SizeConst = 128)] public string DeviceString;
        public int StateFlags;
        [MarshalAs(UnmanagedType.ByValTStr, SizeConst = 128)] public string DeviceID;
        [MarshalAs(UnmanagedType.ByValTStr, SizeConst = 128)] public string DeviceKey;
    }
    [StructLayout(LayoutKind.Sequential, CharSet = CharSet.Unicode)]
    public struct DEVMODE {
        [MarshalAs(UnmanagedType.ByValTStr, SizeConst = 32)] public string dmDeviceName;
        public short dmSpecVersion; public short dmDriverVersion; public short dmSize; public short dmDriverExtra;
        public int dmFields; public int dmPositionX; public int dmPositionY; public int dmDisplayOrientation; public int dmDisplayFixedOutput;
        public short dmColor; public short dmDuplex; public short dmYResolution; public short dmTTOption; public short dmCollate;
        [MarshalAs(UnmanagedType.ByValTStr, SizeConst = 32)] public string dmFormName;
        public short dmLogPixels; public int dmBitsPerPel; public int dmPelsWidth; public int dmPelsHeight;
        public int dmDisplayFlags; public int dmDisplayFrequency;
        public int dmICMMethod; public int dmICMIntent; public int dmMediaType; public int dmDitherType;
        public int dmReserved1; public int dmReserved2; public int dmPanningWidth; public int dmPanningHeight;
    }
    [DllImport("user32.dll", CharSet = CharSet.Unicode)]
    static extern bool EnumDisplayDevices(string lpDevice, uint iDevNum, ref DISPLAY_DEVICE lpDisplayDevice, uint dwFlags);
    [DllImport("user32.dll", CharSet = CharSet.Unicode)]
    static extern bool EnumDisplaySettings(string deviceName, int modeNum, ref DEVMODE devMode);

    public static string[] Get() {
        var list = new List<string>();
        var dd = new DISPLAY_DEVICE(); dd.cb = Marshal.SizeOf(typeof(DISPLAY_DEVICE));
        for (uint i = 0; EnumDisplayDevices(null, i, ref dd, 0); i++) {
            if ((dd.StateFlags & 1) != 0) {
                var cur = new DEVMODE(); cur.dmSize = (short)Marshal.SizeOf(typeof(DEVMODE));
                if (EnumDisplaySettings(dd.DeviceName, -1, ref cur)) {
                    int max = cur.dmDisplayFrequency;
                    var m = new DEVMODE(); m.dmSize = (short)Marshal.SizeOf(typeof(DEVMODE));
                    for (int k = 0; EnumDisplaySettings(dd.DeviceName, k, ref m); k++) {
                        bool interlaced = (m.dmDisplayFlags & 2) != 0;
                        if (!interlaced && m.dmPelsWidth == cur.dmPelsWidth && m.dmPelsHeight == cur.dmPelsHeight && m.dmDisplayFrequency > max)
                            max = m.dmDisplayFrequency;
                    }
                    list.Add(dd.DeviceName + "|" + cur.dmPelsWidth + "|" + cur.dmPelsHeight + "|" + cur.dmDisplayFrequency + "|" + max);
                }
            }
            dd = new DISPLAY_DEVICE(); dd.cb = Marshal.SizeOf(typeof(DISPLAY_DEVICE));
        }
        return list.ToArray();
    }
}
'@

function Get-FpsDisplays {
    if (-not ('FpsDisplayNative' -as [type])) { Add-Type -TypeDefinition $script:FpsDisplaySource -ErrorAction Stop }
    @([FpsDisplayNative]::Get() | ForEach-Object {
            $p = $_ -split '\|'
            [pscustomobject]@{ Name = $p[0]; Width = [int]$p[1]; Height = [int]$p[2]; CurrentHz = [int]$p[3]; MaxHz = [int]$p[4] }
        })
}

function Get-FpsSystemInfo {
    $os = Invoke-FpsSafe {
        $o = Get-CimInstance Win32_OperatingSystem -ErrorAction Stop
        [pscustomobject]@{ Caption = "$($o.Caption)".Trim(); Build = [int]$o.BuildNumber }
    }
    $cpu = Invoke-FpsSafe {
        $c = Get-CimInstance Win32_Processor -ErrorAction Stop | Select-Object -First 1
        [pscustomobject]@{ Name = "$($c.Name)".Trim(); Cores = $c.NumberOfCores; Threads = $c.NumberOfLogicalProcessors }
    }
    $gpus = @(Invoke-FpsSafe { Get-FpsGpuInfo })
    $gpus = @($gpus | Where-Object { $_ })
    $ram = Invoke-FpsSafe {
        $sticks = @(Get-CimInstance Win32_PhysicalMemory -ErrorAction Stop)
        $total = ($sticks | Measure-Object -Property Capacity -Sum).Sum
        if (-not $total) { $total = (Get-CimInstance Win32_ComputerSystem -ErrorAction Stop).TotalPhysicalMemory; $sticks = @() }
        [pscustomobject]@{ GB = [math]::Round($total / 1GB); Sticks = if ($sticks.Count) { $sticks.Count } else { $null } }
    }

    [pscustomobject]@{
        Now          = Get-Date
        Os           = $os
        Cpu          = $cpu
        Gpus         = $gpus
        PrimaryGpu   = if ($gpus.Count) { Select-FpsPrimaryGpu $gpus } else { $null }
        RamGB        = if ($ram) { $ram.GB } else { $null }
        RamSticks    = if ($ram) { $ram.Sticks } else { $null }
        SystemDrive  = Invoke-FpsSafe { Get-FpsSystemDrive }
        PowerPlan    = Invoke-FpsSafe { Get-FpsPowerPlan }
        GameMode     = Invoke-FpsSafe { Get-FpsGameMode }
        Hags         = Invoke-FpsSafe { Get-FpsHags }
        StartupCount = Invoke-FpsSafe { Get-FpsStartupCount }
        Displays     = @(Invoke-FpsSafe { Get-FpsDisplays } | Where-Object { $_ })
    }
}
