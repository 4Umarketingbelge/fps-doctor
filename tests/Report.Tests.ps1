function Test-FpsCheckZzzBroken { param($Sys) throw 'boom' }

It 'a throwing check becomes an Info finding instead of crashing' {
    $f = @(Invoke-FpsChecks -Sys (New-TestSys) -CheckNames 'Test-FpsCheckZzzBroken')
    Assert-Equal 1 $f.Count
    Assert-Equal 'check.failed' $f[0].Key
    Assert-Equal 'Info' $f[0].Severity
}

It 'headline is the heaviest Bad/Warn finding' {
    $f = @(
        (New-FpsFinding -Id a -Severity Warn -Key 'ram.low' -FormatArgs 8 -Weight 40)
        (New-FpsFinding -Id b -Severity Warn -Key 'display.hz' -FormatArgs 60, 144 -Weight 80)
        (New-FpsFinding -Id c -Severity Info -Key 'upscale.fsr' -Weight 99)
    )
    Assert-Equal 'b' (Get-FpsHeadline $f).Id
}

It 'no Bad/Warn means no headline and the all-good text in markdown' {
    $script:FpsLang = 'en'
    $f = @(New-FpsFinding -Id ok -Severity Ok -Key 'gamemode.ok')
    Assert-Equal $null (Get-FpsHeadline $f)
    $md = ConvertTo-FpsMarkdown -Sys (New-TestSys) -Findings $f
    Assert-True ($md -match [regex]::Escape((Get-FpsText 'main.allgood'))) 'all-good text missing'
}

It 'markdown lists severities in order Bad, Warn, Info, Ok and links the repo' {
    $script:FpsLang = 'en'
    $f = @(
        (New-FpsFinding -Id ok -Severity Ok -Key 'gamemode.ok')
        (New-FpsFinding -Id i -Severity Info -Key 'upscale.fsr' -Tip 'upscaling')
        (New-FpsFinding -Id b -Severity Bad -Key 'power.saver' -Weight 70)
        (New-FpsFinding -Id w -Severity Warn -Key 'ram.low' -FormatArgs 8 -Weight 40)
    )
    $md = ConvertTo-FpsMarkdown -Sys (New-TestSys) -Findings $f
    $pos = @('🔴', '🟡', '🔵', '🟢') | ForEach-Object { $md.IndexOf($_) }
    Assert-True ($pos[0] -lt $pos[1] -and $pos[1] -lt $pos[2] -and $pos[2] -lt $pos[3]) "order: $($pos -join ',')"
    Assert-True ($md -match [regex]::Escape($script:FpsRepoUrl)) 'repo link missing'
    Assert-True ($md -match 'TIPS\.md#upscaling') 'tip link missing'
}

It 'hardware line survives missing data' {
    $script:FpsLang = 'en'
    Assert-True ((Get-FpsHardwareLine (New-NullSys)) -match 'unknown') 'expected unknown'
    Assert-Equal 'AMD Ryzen 5 1500X | Radeon RX 570 Series | 4 GB VRAM | 16 GB RAM' (Get-FpsHardwareLine (New-TestSys))
}
