function Set-SessionEnvironment {
    [CmdletBinding()]
    param(
        [string]$Provider,
        [string]$Profile,
        [string]$Model,
        [switch]$AllowUnauthenticated
    )

    $resolved = Get-ResolvedEnvironment -Provider $Provider -Profile $Profile -Model $Model
    if ($resolved.RequiresLogin -and (-not $AllowUnauthenticated)) {
        throw "Profile '$($resolved.ProfileInfo.Name)' requires a managed AWS session. Run 'Login-AWS $($resolved.ProfileInfo.Name)' first."
    }

    foreach ($name in @("AWS_ACCESS_KEY_ID", "AWS_SECRET_ACCESS_KEY", "AWS_SESSION_TOKEN", "AWS_CONFIG_FILE", "AWS_SHARED_CREDENTIALS_FILE", "AWS_PROFILE", "AWS_DEFAULT_PROFILE", "AWS_BEARER_TOKEN_BEDROCK")) {
        Remove-Item -Path "Env:$name" -ErrorAction SilentlyContinue
    }

    foreach ($entry in $resolved.EnvironmentVariables.GetEnumerator()) {
        Set-Item -Path "Env:$($entry.Key)" -Value ([string]$entry.Value)
    }
    Set-Item -Path "Env:AI_PROCESS_ENV_UPDATED_AT" -Value ([DateTimeOffset]::UtcNow.ToString("o"))

    $awsProfileValue = if (
        $resolved.EnvironmentVariables.Contains("AWS_PROFILE") -and
        (-not [string]::IsNullOrWhiteSpace([string]$resolved.EnvironmentVariables.AWS_PROFILE))
    ) {
        [string]$resolved.EnvironmentVariables.AWS_PROFILE
    }
    else {
        [string]$resolved.ProfileInfo.Name
    }

    return [PSCustomObject]@{
        Provider = $resolved.ProviderInfo.Name
        ProviderDisplayName = $resolved.ProviderInfo.Config.displayName
        ProfileAlias = $resolved.ProfileInfo.Name
        AWSProfile = $awsProfileValue
        SourceAWSProfile = $resolved.ProfileInfo.Profile
        Region = $resolved.ProfileInfo.Region
        ModelAlias = $resolved.ModelInfo.Name
        ModelDisplayName = $resolved.ModelInfo.DisplayName
        ModelId = $resolved.ModelInfo.Model
        AuthMode = $resolved.ProfileInfo.AuthMode
        RequiresLogin = $resolved.RequiresLogin
        SessionExpiresAt = if ($resolved.ManagedContext) { $resolved.ManagedContext.ExpiresAt } else { $null }
        ApiKeyName = if ($resolved.ApiKeyContext) { $resolved.ApiKeyContext.ApiKeyName } else { $null }
        ApiKeySource = if ($resolved.ApiKeyContext) { $resolved.ApiKeyContext.Path } else { $null }
        EnvironmentVariables = [PSCustomObject]$resolved.EnvironmentVariables
    }
}
