function Get-ResolvedEnvironment {
    [CmdletBinding()]
    param(
        [string]$Provider,
        [string]$Profile,
        [string]$Model
    )

    $providerInfo = Get-ProviderConfig -Name $Provider
    $profileInfo = Resolve-ProfileConfig -Name $Profile
    $modelInfo = Resolve-ModelConfig -Provider $providerInfo.Name -Name $Model

    $environmentVariables = [ordered]@{
        AI_PROVIDER = $providerInfo.Name
        AI_PROFILE_ALIAS = $profileInfo.Name
        AI_AUTH_MODE = $profileInfo.AuthMode
        AI_MODEL_ALIAS = $modelInfo.Name
        AWS_REGION = $profileInfo.Region
        AWS_DEFAULT_REGION = $profileInfo.Region
        ANTHROPIC_MODEL = $modelInfo.Model
    }

    if ($providerInfo.Name -eq "bedrock") {
        $environmentVariables.AWS_SDK_LOAD_CONFIG = "1"
    }

    foreach ($key in $providerInfo.Config.env.Keys) {
        $environmentVariables[$key] = [string]$providerInfo.Config.env[$key]
    }

    $requiresLogin = $false
    $managedContext = $null
    $apiKeyContext = $null

    if ($profileInfo.AuthMode -eq "managed-session") {
        $managedContext = Get-ManagedAwsProfileContext -ProfileInfo $profileInfo
        $environmentVariables.AWS_PROFILE = $managedContext.ManagedProfileName
        $environmentVariables.AWS_DEFAULT_PROFILE = $managedContext.ManagedProfileName
        $environmentVariables.AWS_CONFIG_FILE = $managedContext.ConfigPath
        $environmentVariables.AWS_SHARED_CREDENTIALS_FILE = $managedContext.CredentialsPath
        $requiresLogin = -not $managedContext.HasValidSession
    }
    elseif ($profileInfo.AuthMode -eq "bedrock-api-key") {
        $apiKeyContext = Get-BedrockApiKeyContext -ProfileInfo $profileInfo
        $environmentVariables.AWS_BEARER_TOKEN_BEDROCK = $apiKeyContext.ApiKey
    }
    else {
        $environmentVariables.AWS_PROFILE = $profileInfo.Profile
        $environmentVariables.AWS_DEFAULT_PROFILE = $profileInfo.Profile
    }

    return @{
        ProviderInfo = $providerInfo
        ProfileInfo = $profileInfo
        ModelInfo = $modelInfo
        EnvironmentVariables = $environmentVariables
        RequiresLogin = $requiresLogin
        ManagedContext = $managedContext
        ApiKeyContext = $apiKeyContext
    }
}
