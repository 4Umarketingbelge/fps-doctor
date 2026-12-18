function Invoke-FpsDoctor {
    [CmdletBinding()]
    param(
        [ValidateSet('auto', 'en', 'ru')][string]$Lang = 'auto',
        [string]$OutFile,
        [switch]$NoSave
    )
    $script:FpsLang = Resolve-FpsLanguage -Lang $Lang

    Write-Host ''
    Write-Host "  $(Get-FpsText 'app.scanning')" -ForegroundColor DarkGray
    $sys = Get-FpsSystemInfo
    $findings = @(Invoke-FpsChecks -Sys $sys)

    Write-FpsConsoleReport -Sys $sys -Findings $findings

    if (-not $NoSave) {
        if (-not $OutFile) {
            $desktop = [Environment]::GetFolderPath('Desktop')
            if (-not $desktop -or -not (Test-Path $desktop)) { $desktop = $env:TEMP }
            $OutFile = Join-Path $desktop 'fps-doctor-report.md'
        }
        try {
            $md = ConvertTo-FpsMarkdown -Sys $sys -Findings $findings
            [System.IO.File]::WriteAllText($OutFile, $md, (New-Object System.Text.UTF8Encoding $true))
            Write-Host "  $(Get-FpsText 'report.saved' -FormatArgs $OutFile)" -ForegroundColor Green
            Write-Host "  $(Get-FpsText 'report.share')" -ForegroundColor DarkGray
        } catch {
            Write-Host "  $(Get-FpsText 'report.failed' -FormatArgs $_.Exception.Message)" -ForegroundColor Yellow
        }
    }
    Write-Host "  $(Get-FpsText 'report.star' -FormatArgs $script:FpsRepoUrl)" -ForegroundColor DarkGray
    Write-Host ''
}
