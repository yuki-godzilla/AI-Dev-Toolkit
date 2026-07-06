function Resolve-ProfileConfig {
    [CmdletBinding()]
    param(
        [string]$Name
    )

    $profiles = Read-JsonConfig -RelativePath "profiles\aws.json"
    $profileName = if ($Name) { $Name } else { (Get-DefaultConfig).profile }

    if (-not $profiles.ContainsKey($profileName)) {
        throw "Unknown AWS profile alias: $profileName"
    }

    $profileConfig = $profiles[$profileName]
    return @{
        Name = $profileName
        Profile = $profileConfig.profile
        Region = $profileConfig.region
        AuthMode = if ($profileConfig.ContainsKey("authMode")) { [string]$profileConfig.authMode } else { "direct" }
        ApiKeyCsvPath = if ($profileConfig.ContainsKey("apiKeyCsvPath")) { [string]$profileConfig.apiKeyCsvPath } else { $null }
        ApiKeyName = if ($profileConfig.ContainsKey("apiKeyName")) { [string]$profileConfig.apiKeyName } else { $null }
    }
}
