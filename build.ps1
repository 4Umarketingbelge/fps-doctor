# Builds dist/fps-doctor.ps1: one self-contained, readable file.
# Usage: powershell -File build.ps1
$ErrorActionPreference = 'Stop'
$src = Join-Path $PSScriptRoot 'src'
. (Join-Path $src 'load.ps1')

$utf8 = New-Object System.Text.UTF8Encoding $true
$sb = New-Object System.Text.StringBuilder
[void]$sb.AppendLine("# FPS Doctor $script:FpsVersion - why is my FPS low? $script:FpsRepoUrl")
[void]$sb.AppendLine('# READ-ONLY: this script only reads system information.')
[void]$sb.AppendLine('# It changes nothing, needs no admin rights and sends nothing over the network.')
[void]$sb.AppendLine('# Built from the files in src/ - read them there, they are easier to review.')
[void]$sb.AppendLine('# Non-English text is written as [char] codes here so this file is plain ASCII.')
[void]$sb.AppendLine('')

foreach ($file in (Get-FpsSourceFiles -SrcRoot $src)) {
    $rel = $file.Substring($PSScriptRoot.Length + 1) -replace '\\', '/'
    [void]$sb.AppendLine("#region $rel")
    [void]$sb.AppendLine(([System.IO.File]::ReadAllText($file, $utf8)).TrimEnd())
    [void]$sb.AppendLine("#endregion")
    [void]$sb.AppendLine('')
}
[void]$sb.AppendLine('Invoke-FpsDoctor @args')

# The output must be plain ASCII with no BOM. `irm ... | iex` keeps a BOM as a
# character, and PowerShell then fails on the first line. A plain file without a
# BOM is read by PS 5.1 as ANSI, which breaks Cyrillic. So every non-ASCII
# character inside a string becomes $([char]0xNNNN).
function ConvertTo-FpsAsciiChar([char]$c) { '$([char]0x{0:X4})' -f [int]$c }

function ConvertTo-FpsAsciiScript([string]$Text) {
    $tokens = $null; $errors = $null
    [void][System.Management.Automation.Language.Parser]::ParseInput($Text, [ref]$tokens, [ref]$errors)
    if ($errors.Count) { throw "Combined source has parse errors: $($errors[0])" }
    $out = New-Object System.Text.StringBuilder
    $pos = 0
    foreach ($t in $tokens) {
        $raw = $t.Extent.Text
        if ($raw -notmatch '[^\x00-\x7F]') { continue }
        [void]$out.Append($Text.Substring($pos, $t.Extent.StartOffset - $pos))
        $new = New-Object System.Text.StringBuilder
        switch ($t.Kind) {
            'StringLiteral' {
                # 'text' -> "text" with escapes, so $([char]...) can be expanded
                [void]$new.Append('"')
                foreach ($c in $t.Value.ToCharArray()) {
                    if ([int]$c -gt 0x7F) { [void]$new.Append((ConvertTo-FpsAsciiChar $c)) }
                    elseif ($c -eq '`' -or $c -eq '$' -or $c -eq '"') { [void]$new.Append('`').Append($c) }
                    else { [void]$new.Append($c) }
                }
                [void]$new.Append('"')
            }
            { $_ -in 'StringExpandable', 'HereStringExpandable' } {
                foreach ($c in $raw.ToCharArray()) {
                    if ([int]$c -gt 0x7F) { [void]$new.Append((ConvertTo-FpsAsciiChar $c)) } else { [void]$new.Append($c) }
                }
            }
            'Comment' { [void]$new.Append(($raw -replace '[^\x00-\x7F]', '?')) }
            default { throw "Non-ASCII text outside a string at line $($t.Extent.StartLineNumber): $raw" }
        }
        [void]$out.Append($new.ToString())
        $pos = $t.Extent.EndOffset
    }
    [void]$out.Append($Text.Substring($pos))
    $result = $out.ToString()
    if ($result -match '[^\x00-\x7F]') { throw 'Build output still has non-ASCII characters' }
    $result
}

$dist = Join-Path $PSScriptRoot 'dist'
if (-not (Test-Path $dist)) { New-Item -ItemType Directory -Path $dist | Out-Null }
$out = Join-Path $dist 'fps-doctor.ps1'
$text = ConvertTo-FpsAsciiScript ($sb.ToString().TrimStart([char]0xFEFF))
[System.IO.File]::WriteAllText($out, $text, (New-Object System.Text.ASCIIEncoding))

$tokens = $null; $errors = $null
[void][System.Management.Automation.Language.Parser]::ParseFile($out, [ref]$tokens, [ref]$errors)
if ($errors.Count) { $errors | ForEach-Object { Write-Host $_ -ForegroundColor Red }; throw "dist/fps-doctor.ps1 has parse errors" }
Write-Host "Built $out ($([math]::Round((Get-Item $out).Length / 1KB)) KB)" -ForegroundColor Green
