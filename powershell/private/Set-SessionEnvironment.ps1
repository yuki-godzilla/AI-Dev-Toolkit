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

    foreach ($name in @("AWS_ACCESS_KEY_ID", "AWS_SECRET_ACCESS_KEY", "AWS_SESSION_TOKEN", "AWS_CONFIG_FILE", "AWS_SHARED_CREDENTIALS_FILE")) {
        Remove-Item -Path "Env:$name" -ErrorAction SilentlyContinue
    }

    foreach ($entry in $resolved.EnvironmentVariables.GetEnumerator()) {
        Set-Item -Path "Env:$($entry.Key)" -Value ([string]$entry.Value)
    }

    return [PSCustomObject]@{
        Provider = $resolved.ProviderInfo.Name
        ProviderDisplayName = $resolved.ProviderInfo.Config.displayName
        ProfileAlias = $resolved.ProfileInfo.Name
        AWSProfile = [string]$resolved.EnvironmentVariables.AWS_PROFILE
        SourceAWSProfile = $resolved.ProfileInfo.Profile
        Region = $resolved.ProfileInfo.Region
        ModelAlias = $resolved.ModelInfo.Name
        ModelDisplayName = $resolved.ModelInfo.DisplayName
        ModelId = $resolved.ModelInfo.Model
        AuthMode = $resolved.ProfileInfo.AuthMode
        RequiresLogin = $resolved.RequiresLogin
        SessionExpiresAt = if ($resolved.ManagedContext) { $resolved.ManagedContext.ExpiresAt } else { $null }
        EnvironmentVariables = [PSCustomObject]$resolved.EnvironmentVariables
    }
}
