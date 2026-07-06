function Set-Default {
    [CmdletBinding()]
    param(
        [string]$Provider,
        [string]$Profile,
        [string]$Model
    )

    $defaults = Get-DefaultConfig
    $newProvider = if ($Provider) { (Get-ProviderConfig -Name $Provider).Name } else { $defaults.provider }
    $newProfile = if ($Profile) { (Resolve-ProfileConfig -Name $Profile).Name } else { $defaults.profile }
    $newModel = if ($Model) { (Resolve-ModelConfig -Provider $newProvider -Name $Model).Name } else { $defaults.model }

    $updated = @{
        provider = $newProvider
        profile = $newProfile
        model = $newModel
    }

    Write-JsonConfig -RelativePath "defaults.json" -Data $updated
    $current = Set-SessionEnvironment -Provider $newProvider -Profile $newProfile -Model $newModel -AllowUnauthenticated
    $userEnvironment = @{}
    foreach ($property in $current.EnvironmentVariables.PSObject.Properties) {
        $userEnvironment[$property.Name] = [string]$property.Value
    }
    foreach ($optionalKey in @("AWS_PROFILE", "AWS_DEFAULT_PROFILE", "AWS_CONFIG_FILE", "AWS_SHARED_CREDENTIALS_FILE", "AWS_BEARER_TOKEN_BEDROCK")) {
        if (-not $userEnvironment.ContainsKey($optionalKey)) {
            $userEnvironment[$optionalKey] = $null
        }
    }

    Set-UserEnvironment -Values $userEnvironment
    $null = Update-VSCodeSettings
    Write-ToolkitLog -Message "Defaults updated: provider=$newProvider profile=$newProfile model=$newModel"
    return [PSCustomObject]$updated
}
