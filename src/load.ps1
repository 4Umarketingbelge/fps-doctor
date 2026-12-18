# Source order shared by the dev loader, the tests and build.ps1.
function Get-FpsSourceFiles {
    param([string]$SrcRoot)
    $files = @()
    $files += Join-Path $SrcRoot 'Core\I18n.ps1'
    $files += Get-ChildItem (Join-Path $SrcRoot 'Strings') -Filter '*.ps1' | Sort-Object Name | ForEach-Object FullName
    foreach ($f in 'Finding.ps1', 'Tiers.ps1', 'Collect.ps1', 'Report.ps1') { $files += Join-Path $SrcRoot "Core\$f" }
    $files += Get-ChildItem (Join-Path $SrcRoot 'Checks') -Filter '*.ps1' | Sort-Object Name | ForEach-Object FullName
    $files += Join-Path $SrcRoot 'Main.ps1'
    $files
}

foreach ($__fpsFile in (Get-FpsSourceFiles -SrcRoot $PSScriptRoot)) { . $__fpsFile }
Remove-Variable __fpsFile
