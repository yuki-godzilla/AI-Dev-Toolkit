function Set-SessionEnvironment {
    [CmdletBinding()]
    param(
        [string]$Provider,
        [string]$Profile,
        [string]$Model
    )

    $providerInfo = Get-ProviderConfig -Name $Provider
    $profileInfo = Resolve-ProfileConfig -Name $Profile
    $modelInfo = Resolve-ModelConfig -Provider $providerInfo.Name -Name $Model

    $env:AI_PROVIDER = $providerInfo.Name
    $env:AWS_PROFILE = $profileInfo.Profile
    $env:AWS_REGION = $profileInfo.Region
    $env:ANTHROPIC_MODEL = $modelInfo.Model

    foreach ($key in $providerInfo.Config.env.Keys) {
        Set-Item -Path "Env:$key" -Value ([string]$providerInfo.Config.env[$key])
    }

    return [PSCustomObject]@{
        Provider = $providerInfo.Name
        ProviderDisplayName = $providerInfo.Config.displayName
        ProfileAlias = $profileInfo.Name
        AWSProfile = $profileInfo.Profile
        Region = $profileInfo.Region
        ModelAlias = $modelInfo.Name
        ModelDisplayName = $modelInfo.DisplayName
        ModelId = $modelInfo.Model
        EnvironmentVariables = [PSCustomObject]@{
            AI_PROVIDER = $env:AI_PROVIDER
            AWS_PROFILE = $env:AWS_PROFILE
            AWS_REGION = $env:AWS_REGION
            CLAUDE_CODE_USE_BEDROCK = $env:CLAUDE_CODE_USE_BEDROCK
            ANTHROPIC_MODEL = $env:ANTHROPIC_MODEL
        }
    }
}
