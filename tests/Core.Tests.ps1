It 'en and ru have the same string keys' {
    $en = @($script:FpsStrings['en'].Keys | Sort-Object)
    $ru = @($script:FpsStrings['ru'].Keys | Sort-Object)
    $missingRu = @($en | Where-Object { $ru -notcontains $_ })
    $missingEn = @($ru | Where-Object { $en -notcontains $_ })
    Assert-Equal 0 $missingRu.Count "missing in ru: $($missingRu -join ', ')"
    Assert-Equal 0 $missingEn.Count "missing in en: $($missingEn -join ', ')"
}

It 'every finding key used by checks has a title string' {
    $src = Get-ChildItem (Join-Path $RepoRoot 'src\Checks') -Filter *.ps1 | Get-Content -Raw
    $keys = [regex]::Matches(($src -join "`n"), "-Key '([^']+)'") | ForEach-Object { $_.Groups[1].Value } | Sort-Object -Unique
    foreach ($k in $keys) { Assert-True (Test-FpsTextExists "$k.title") "no string for $k.title" }
}

It 'Get-FpsText formats arguments and falls back to the key' {
    $script:FpsLang = 'en'
    Assert-Equal 'Only 8 GB of RAM' (Get-FpsText 'ram.low.title' -FormatArgs 8)
    Assert-Equal 'no.such.key' (Get-FpsText 'no.such.key')
}

It 'Get-FpsText uses Russian when selected' {
    $script:FpsLang = 'ru'
    Assert-Equal 'Всего 8 ГБ ОЗУ' (Get-FpsText 'ram.low.title' -FormatArgs 8)
    $script:FpsLang = 'en'
}

It 'Resolve-FpsLanguage picks ru for Russian Windows and en otherwise' {
    Assert-Equal 'ru' (Resolve-FpsLanguage -Lang 'auto' -UiCulture 'ru')
    Assert-Equal 'en' (Resolve-FpsLanguage -Lang 'auto' -UiCulture 'de')
    Assert-Equal 'en' (Resolve-FpsLanguage -Lang 'en' -UiCulture 'ru')
}

It 'all PowerShell files are UTF-8 with BOM (PS 5.1 needs it for Cyrillic)' {
    $files = Get-ChildItem $RepoRoot -Recurse -Filter *.ps1 | Where-Object { $_.FullName -notmatch '\\(dist|\.git)\\' }
    foreach ($f in $files) {
        $b = [System.IO.File]::ReadAllBytes($f.FullName)
        Assert-True ($b.Length -ge 3 -and $b[0] -eq 0xEF -and $b[1] -eq 0xBB -and $b[2] -eq 0xBF) "$($f.Name) has no UTF-8 BOM"
    }
}

It 'dist/fps-doctor.ps1 is plain ASCII with no BOM (so irm | iex works)' {
    $b = [System.IO.File]::ReadAllBytes((Join-Path $RepoRoot 'dist\fps-doctor.ps1'))
    Assert-True ($b[0] -ne 0xEF) 'dist starts with a BOM'
    Assert-True (@($b | Where-Object { $_ -gt 0x7F }).Count -eq 0) 'dist has non-ASCII bytes'
}

It 'dist keeps the Russian and emoji text exact after escaping' {
    $dist = Join-Path $RepoRoot 'dist\fps-doctor.ps1'
    $probe = @"
`$t = [IO.File]::ReadAllText('$dist') -replace 'Invoke-FpsDoctor @args\s*$', ''
Invoke-Expression `$t
`$v = @(`$script:FpsStrings['ru']['app.tagline'], `$script:FpsMarkdownIcon['Bad'])
(`$v | ForEach-Object { ([int[]]`$_.ToCharArray()) -join ',' }) -join ';'
"@
    $enc = [Convert]::ToBase64String([Text.Encoding]::Unicode.GetBytes($probe))
    $got = (& powershell -NoProfile -NonInteractive -EncodedCommand $enc | Out-String).Trim()
    $want = (@($script:FpsStrings['ru']['app.tagline'], $script:FpsMarkdownIcon['Bad']) |
        ForEach-Object { ([int[]]$_.ToCharArray()) -join ',' }) -join ';'
    Assert-Equal $want $got
}

It 'every Tip used by a check has an anchor in docs/TIPS.md' {
    $tips = Get-Content (Join-Path $RepoRoot 'docs\TIPS.md') -Raw -Encoding UTF8
    $src = (Get-ChildItem (Join-Path $RepoRoot 'src\Checks') -Filter *.ps1 | Get-Content -Raw) -join "`n"
    $ids = [regex]::Matches($src, "-Tip '([^']+)'") | ForEach-Object { $_.Groups[1].Value } | Sort-Object -Unique
    foreach ($id in $ids) { Assert-True ($tips -match "<a id=""$id""></a>") "TIPS.md has no anchor for $id" }
}
