function Resolve-ModelConfig {
    [CmdletBinding()]
    param(
        [string]$Provider,
        [string]$Name
    )

    $providerName = if ($Provider) { $Provider } else { (Get-DefaultConfig).provider }
    $modelName = if ($Name) { $Name } else { (Get-DefaultConfig).model }
    $providerModels = Read-JsonConfig -RelativePath "models\$providerName.json"
    if (-not $providerModels.ContainsKey($modelName)) {
        throw "Unknown model alias '$modelName' for provider '$providerName'"
    }

    $modelConfig = $providerModels[$modelName]
    return @{
        Name = $modelName
        Model = $modelConfig.model
        VSCodeModel = if ($modelConfig.ContainsKey("claudeCodeModel")) { $modelConfig.claudeCodeModel } else { $modelConfig.model }
        DisplayName = $modelConfig.displayName
        Provider = $providerName
    }
}
