$script:FpsVersion = '0.1.0'
$script:FpsRepoUrl = 'https://github.com/4Umarketingbelge/fps-doctor'
$script:FpsStrings = @{}
$script:FpsLang = 'en'

function Resolve-FpsLanguage {
    param([string]$Lang = 'auto', [string]$UiCulture = (Get-UICulture).TwoLetterISOLanguageName)
    if ($Lang -and $Lang -ne 'auto') { return $Lang.ToLowerInvariant() }
    if ($UiCulture -eq 'ru') { return 'ru' }
    'en'
}

function Get-FpsText {
    param([string]$Key, [object[]]$FormatArgs = @())
    $text = $null
    if ($script:FpsStrings.ContainsKey($script:FpsLang)) { $text = $script:FpsStrings[$script:FpsLang][$Key] }
    if ($null -eq $text) { $text = $script:FpsStrings['en'][$Key] }
    if ($null -eq $text) { return $Key }
    if ($FormatArgs -and $FormatArgs.Count -gt 0) { return ($text -f $FormatArgs) }
    $text
}

function Test-FpsTextExists {
    param([string]$Key)
    $script:FpsStrings['en'].ContainsKey($Key)
}
