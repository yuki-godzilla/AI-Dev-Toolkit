function Login-AWS {
    [CmdletBinding()]
    param(
        [string]$Profile
    )

    $profileInfo = Resolve-ProfileConfig -Name $Profile
    Write-ToolkitLog -Message "Authenticating with AWS profile '$($profileInfo.Profile)'"

    if ($profileInfo.AuthMode -eq "managed-session") {
        $managedContext = Update-ManagedAwsSession -ProfileInfo $profileInfo
        $awsEnvironment = @{
            AWS_PROFILE = $managedContext.ManagedProfileName
            AWS_DEFAULT_PROFILE = $managedContext.ManagedProfileName
            AWS_CONFIG_FILE = $managedContext.ConfigPath
            AWS_SHARED_CREDENTIALS_FILE = $managedContext.CredentialsPath
            AWS_REGION = $profileInfo.Region
            AWS_DEFAULT_REGION = $profileInfo.Region
            AWS_SDK_LOAD_CONFIG = "1"
        }
        $identity = Invoke-AwsCli -Arguments @(
            "sts", "get-caller-identity",
            "--profile", $managedContext.ManagedProfileName
        ) -EnvironmentVariables $awsEnvironment

        $current = Set-SessionEnvironment -Profile $profileInfo.Name
        $userEnvironment = @{}
        foreach ($property in $current.EnvironmentVariables.PSObject.Properties) {
            $userEnvironment[$property.Name] = [string]$property.Value
        }
        Set-UserEnvironment -Values $userEnvironment
        $null = Update-VSCodeSettings -Profile $profileInfo.Name

        Write-ToolkitLog -Message "Managed AWS session updated for '$($profileInfo.Name)'"
        return [PSCustomObject]@{
            ProfileAlias = $profileInfo.Name
            SourceProfile = $profileInfo.Profile
            AWSProfile = $managedContext.ManagedProfileName
            AuthMode = $profileInfo.AuthMode
            SessionExpiresAt = $managedContext.ExpiresAt
            Identity = $identity
            CurrentProcessUpdated = $true
            UserEnvironmentUpdated = $true
            VSCodeSettingsUpdated = $true
            CredentialsFile = $managedContext.CredentialsPath
            ConfigFile = $managedContext.ConfigPath
        }
    }

    $identity = Invoke-AwsCli -Arguments @("sts", "get-caller-identity", "--profile", $profileInfo.Profile)
    return [PSCustomObject]@{
        ProfileAlias = $profileInfo.Name
        SourceProfile = $profileInfo.Profile
        AWSProfile = $profileInfo.Profile
        AuthMode = $profileInfo.AuthMode
        Identity = $identity
    }
}
