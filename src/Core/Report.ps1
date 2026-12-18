$script:FpsSeverityOrder = @{ Bad = 0; Warn = 1; Info = 2; Ok = 3 }

function Invoke-FpsChecks {
    param($Sys, [string[]]$CheckNames)
    if (-not $CheckNames) { $CheckNames = @(Get-Command -Name 'Test-FpsCheck*' -CommandType Function | ForEach-Object Name) }
    foreach ($name in $CheckNames) {
        try {
            & $name -Sys $Sys
        } catch {
            $short = $name -replace '^Test-FpsCheck', ''
            New-FpsFinding -Id "error.$short" -Severity Info -Key 'check.failed' -FormatArgs $short, $_.Exception.Message
        }
    }
}

function Sort-FpsFindings {
    param([object[]]$Findings)
    @($Findings | Where-Object { $_ } | Sort-Object @{ Expression = { $script:FpsSeverityOrder[$_.Severity] } }, @{ Expression = { $_.Weight }; Descending = $true })
}

function Get-FpsHeadline {
    param([object[]]$Findings)
    $Findings | Where-Object { $_ -and ($_.Severity -eq 'Bad' -or $_.Severity -eq 'Warn') } |
        Sort-Object Weight -Descending | Select-Object -First 1
}

function Format-FpsCpuName {
    param([string]$Name)
    ($Name -replace '\((R|TM)\)', '' -replace '\s+(\d+-Core|Quad-Core|Six-Core|Eight-Core)\s+Processor', '' -replace '\s+(CPU|Processor)\b.*$', '' -replace '\s+with Radeon.*$', '' -replace '\s{2,}', ' ').Trim()
}

function Get-FpsHardwareLine {
    param($Sys)
    $unknown = Get-FpsText 'hw.unknown'
    $parts = @()
    $parts += if ($Sys.Cpu) { Format-FpsCpuName $Sys.Cpu.Name } else { $unknown }
    if ($Sys.PrimaryGpu) {
        $parts += ($Sys.PrimaryGpu.Name -replace '\((R|TM)\)', '').Trim()
        if ($Sys.PrimaryGpu.VramGB -and -not $Sys.PrimaryGpu.IsIntegrated) { $parts += Get-FpsText 'hw.vram' -FormatArgs ([math]::Round($Sys.PrimaryGpu.VramGB)) }
    } else { $parts += $unknown }
    if ($Sys.RamGB) { $parts += Get-FpsText 'hw.ram' -FormatArgs $Sys.RamGB }
    $parts -join ' | '
}

$script:FpsConsoleStyle = @{
    Bad  = @{ Mark = '[X] '; Color = 'Red' }
    Warn = @{ Mark = '[!] '; Color = 'Yellow' }
    Info = @{ Mark = '[i] '; Color = 'Cyan' }
    Ok   = @{ Mark = '[OK]'; Color = 'Green' }
}

function Write-FpsConsoleReport {
    param($Sys, [object[]]$Findings)
    $line = '-' * 64
    Write-Host ''
    Write-Host "  FPS Doctor $script:FpsVersion" -ForegroundColor Magenta -NoNewline
    Write-Host "  $(Get-FpsText 'app.tagline')" -ForegroundColor DarkGray
    Write-Host "  $line" -ForegroundColor DarkGray
    Write-Host "  $(Get-FpsText 'hw.title'): " -NoNewline -ForegroundColor Gray
    Write-Host (Get-FpsHardwareLine $Sys) -ForegroundColor White
    Write-Host "  $line" -ForegroundColor DarkGray
    Write-Host ''

    foreach ($f in (Sort-FpsFindings $Findings)) {
        $style = $script:FpsConsoleStyle[$f.Severity]
        Write-Host "  $($style.Mark) " -ForegroundColor $style.Color -NoNewline
        Write-Host (Get-FpsFindingTitle $f) -ForegroundColor White
        $fix = Get-FpsFindingFix $f
        if ($fix) { Write-Host "        -> $fix" -ForegroundColor Gray }
    }

    Write-Host ''
    Write-Host "  $line" -ForegroundColor DarkGray
    $head = Get-FpsHeadline $Findings
    Write-Host "  $(Get-FpsText 'section.main'): " -ForegroundColor Magenta -NoNewline
    if ($head) {
        Write-Host (Get-FpsFindingTitle $head) -ForegroundColor White
        $fix = Get-FpsFindingFix $head
        if ($fix) { Write-Host "  $fix" -ForegroundColor Gray }
    } else {
        Write-Host (Get-FpsText 'main.allgood') -ForegroundColor Green
    }
    Write-Host "  $line" -ForegroundColor DarkGray
}

$script:FpsMarkdownIcon = @{ Bad = '🔴'; Warn = '🟡'; Info = '🔵'; Ok = '🟢' }

function ConvertTo-FpsMarkdown {
    param($Sys, [object[]]$Findings)
    $sb = New-Object System.Text.StringBuilder
    [void]$sb.AppendLine("## $(Get-FpsText 'report.title')")
    [void]$sb.AppendLine('')
    [void]$sb.AppendLine("**$(Get-FpsText 'hw.title'):** $(Get-FpsHardwareLine $Sys)  ")
    if ($Sys.Os) { [void]$sb.AppendLine("**Windows:** $($Sys.Os.Caption) (build $($Sys.Os.Build))") }
    [void]$sb.AppendLine('')

    $head = Get-FpsHeadline $Findings
    [void]$sb.AppendLine("### $(Get-FpsText 'section.main')")
    if ($head) {
        $fix = Get-FpsFindingFix $head
        [void]$sb.AppendLine("**$(Get-FpsFindingTitle $head)**$(if ($fix) { " $fix" })")
    } else {
        [void]$sb.AppendLine((Get-FpsText 'main.allgood'))
    }
    [void]$sb.AppendLine('')

    [void]$sb.AppendLine("### $(Get-FpsText 'section.findings')")
    foreach ($f in (Sort-FpsFindings $Findings)) {
        $line = "- $($script:FpsMarkdownIcon[$f.Severity]) **$(Get-FpsFindingTitle $f)**"
        $fix = Get-FpsFindingFix $f
        if ($fix) { $line += " $fix" }
        $url = Get-FpsTipUrl $f
        if ($url) { $line += " ([$(Get-FpsText 'label.why')]($url))" }
        [void]$sb.AppendLine($line)
    }
    [void]$sb.AppendLine('')
    [void]$sb.AppendLine("<sub>$(Get-FpsText 'report.footer' -FormatArgs $script:FpsVersion) · $script:FpsRepoUrl</sub>")
    $sb.ToString()
}
