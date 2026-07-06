function Get-ProviderConfig {
    [CmdletBinding()]
    param(
        [string]$Name
    )

    $providerName = if ($Name) { $Name } else { (Get-DefaultConfig).provider }
    $providerConfig = Read-JsonConfig -RelativePath "providers\$providerName.json"

    return @{
        Name = $providerName
        Config = $providerConfig
    }
}
