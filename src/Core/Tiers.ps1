# Rough gaming-performance tiers, used only to spot an obvious CPU/GPU mismatch.
# 0 = integrated graphics, 1 = entry, 2 = budget, 3 = mid, 4 = upper-mid, 5 = high-end.
# First matching pattern wins, so put specific patterns before generic ones.

# One rule per line: <regex> => <tier>. Lines starting with # are comments.
$script:FpsGpuTiers = @'
# NVIDIA
RTX\s*50[789]0 => 5
RTX\s*5060 => 4
RTX\s*5050 => 3
RTX\s*40[789]0 => 5
RTX\s*4060 => 4
RTX\s*4050 => 3
RTX\s*30[789]0 => 5
RTX\s*3060 => 4
RTX\s*3050 => 3
RTX\s*20[78]0 => 4
RTX\s*2060 => 3
GTX\s*16[56]0\s*(Ti|Super) => 3
GTX\s*1660 => 3
GTX\s*1650 => 2
GTX\s*1630 => 1
GTX\s*10[78]0 => 3
GTX\s*1060 => 2
GTX\s*1050 => 1
GTX\s*9[78]0 => 2
GTX\s*9[56]0 => 1
\bGT\s*\d{3,4} => 0
\bMX\s*\d{3} => 0
# AMD
RX\s*90[67]0 => 5
RX\s*7[6-9]00\s*(XT|GRE) => 5
RX\s*7[789]00 => 5
RX\s*7600 => 4
RX\s*6[89]\d0 => 5
RX\s*67\d0 => 4
RX\s*66\d0 => 3
RX\s*65\d0 => 1
RX\s*64\d0 => 0
RX\s*5[67]\d0 => 3
RX\s*55\d0 => 2
RX\s*5[0-4]\d0 => 1
Vega\s*(56|64) => 3
Radeon\s*VII => 4
RX\s*(57|58|59|47|48)0\b => 2
RX\s*(55|56|46)0\b => 1
R9\s*(39|29)0 => 2
R9\s*\d{3} => 1
R7\s*\d{3} => 0
# Intel
Arc\s*B5[78]0 => 4
Arc\s*A7[57]0 => 3
Arc\s*A580 => 3
Arc\s*A[35]\d0 => 1
'@ -split "`r?`n" | Where-Object { $_ -match ' => ' -and $_ -notmatch '^\s*#' } | ForEach-Object {
    $p = $_ -split ' => '
    [pscustomobject]@{ Pattern = $p[0].Trim(); Tier = [int]$p[1] }
}

function Get-FpsGpuTier {
    param($Gpu)
    if ($null -eq $Gpu -or -not $Gpu.Name) { return $null }
    if ($Gpu.IsIntegrated) { return 0 }
    foreach ($row in $script:FpsGpuTiers) {
        if ($Gpu.Name -match $row.Pattern) { return $row.Tier }
    }
    $null
}

function Get-FpsCpuTier {
    param([string]$Name)
    if (-not $Name) { return $null }

    if ($Name -match 'Celeron|Pentium|Atom|Athlon|\bFX-|\bA\d{1,2}-\d{4}') { return 1 }

    if ($Name -match 'Ryzen\s+(?:Threadripper\s+)?([3579])\s+(?:PRO\s+)?(\d)(\d)\d{2}([A-Z0-9]*)') {
        $class = [int]$Matches[1]; $gen = [int]$Matches[2]; $suffix = $Matches[4]
        $tier = switch ($gen) { { $_ -le 2 } { 2 } 3 { 3 } 4 { 3 } 5 { 4 } 6 { 4 } default { 5 } }
        if ($class -eq 3) { $tier-- }
        if ($suffix -match 'X3D') { $tier++ }
        if ($suffix -match '^(U|H?S|HX|H|G|GE)$' -and $gen -le 3) { $tier-- }
        return [math]::Max(1, [math]::Min(5, $tier))
    }

    if ($Name -match 'Core\(TM\)\s*Ultra|Core\s+Ultra\s+([579])') {
        if ($Name -match 'Ultra\s+5') { return 4 } else { return 5 }
    }

    if ($Name -match 'i([3579])-(\d{4,5})([A-Z]*)') {
        $class = [int]$Matches[1]; $num = $Matches[2]; $suffix = $Matches[3]
        $gen = if ($num.Length -eq 5) { [int]$num.Substring(0, 2) } else { [int]$num.Substring(0, 1) }
        $tier = if ($gen -le 3) { 1 } elseif ($gen -le 7) { 2 } elseif ($gen -le 10) { 3 } elseif ($gen -le 12) { 4 } else { 5 }
        if ($class -eq 3) { $tier-- }
        if ($suffix -match '^(U|Y|G\d)$') { $tier-- }
        return [math]::Max(1, [math]::Min(5, $tier))
    }

    $null
}
