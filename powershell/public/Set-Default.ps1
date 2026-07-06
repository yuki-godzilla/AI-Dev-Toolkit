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
    Write-ToolkitLog -Message "Defaults updated: provider=$newProvider profile=$newProfile model=$newModel"
    return [PSCustomObject]$updated
}
