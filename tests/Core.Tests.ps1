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

It 'every Tip used by a check has an anchor in docs/TIPS.md' {
    $tips = Get-Content (Join-Path $RepoRoot 'docs\TIPS.md') -Raw -Encoding UTF8
    $src = (Get-ChildItem (Join-Path $RepoRoot 'src\Checks') -Filter *.ps1 | Get-Content -Raw) -join "`n"
    $ids = [regex]::Matches($src, "-Tip '([^']+)'") | ForEach-Object { $_.Groups[1].Value } | Sort-Object -Unique
    foreach ($id in $ids) { Assert-True ($tips -match "<a id=""$id""></a>") "TIPS.md has no anchor for $id" }
}
