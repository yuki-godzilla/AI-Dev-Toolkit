function Get-Models {
    [CmdletBinding()]
    param(
        [string]$Provider
    )

    $providerName = if ($Provider) { $Provider } else { (Get-DefaultConfig).provider }
    $models = Read-JsonConfig -RelativePath "models\$providerName.json"
    foreach ($entry in $models.GetEnumerator()) {
        [PSCustomObject]@{
            Provider = $providerName
            Alias = $entry.Key
            ModelId = $entry.Value.model
            DisplayName = $entry.Value.displayName
        }
    }
}
