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
[void]$sb.AppendLine('')

foreach ($file in (Get-FpsSourceFiles -SrcRoot $src)) {
    $rel = $file.Substring($PSScriptRoot.Length + 1) -replace '\\', '/'
    [void]$sb.AppendLine("#region $rel")
    [void]$sb.AppendLine(([System.IO.File]::ReadAllText($file, $utf8)).TrimEnd())
    [void]$sb.AppendLine("#endregion")
    [void]$sb.AppendLine('')
}
[void]$sb.AppendLine('Invoke-FpsDoctor @args')

$dist = Join-Path $PSScriptRoot 'dist'
if (-not (Test-Path $dist)) { New-Item -ItemType Directory -Path $dist | Out-Null }
$out = Join-Path $dist 'fps-doctor.ps1'
[System.IO.File]::WriteAllText($out, $sb.ToString(), $utf8)

$tokens = $null; $errors = $null
[void][System.Management.Automation.Language.Parser]::ParseFile($out, [ref]$tokens, [ref]$errors)
if ($errors.Count) { $errors | ForEach-Object { Write-Host $_ -ForegroundColor Red }; throw "dist/fps-doctor.ps1 has parse errors" }
Write-Host "Built $out ($([math]::Round((Get-Item $out).Length / 1KB)) KB)" -ForegroundColor Green
