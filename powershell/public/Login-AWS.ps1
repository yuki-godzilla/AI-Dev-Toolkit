function Login-AWS {
    [CmdletBinding()]
    param(
        [string]$Profile
    )

    $profileInfo = Resolve-ProfileConfig -Name $Profile
    if ($profileInfo.AuthMode -eq "bedrock-api-key") {
        Write-ToolkitLog -Message "Validating Bedrock API key for profile '$($profileInfo.Name)'"

        $current = Set-SessionEnvironment -Provider "bedrock" -Profile $profileInfo.Name
        $awsEnvironment = @{}
        foreach ($property in $current.EnvironmentVariables.PSObject.Properties) {
            $awsEnvironment[$property.Name] = [string]$property.Value
        }

        $validation = Invoke-AwsCli -Arguments @(
            "bedrock", "list-foundation-models",
            "--region", $current.Region
        ) -EnvironmentVariables $awsEnvironment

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
        $null = Update-VSCodeSettings -Profile $profileInfo.Name

        Write-ToolkitLog -Message "Bedrock API key validated for '$($profileInfo.Name)'"
        return [PSCustomObject]@{
            ProfileAlias = $profileInfo.Name
            SourceProfile = $profileInfo.Profile
            AWSProfile = $current.AWSProfile
            AuthMode = $profileInfo.AuthMode
            ApiKeyName = $current.ApiKeyName
            ApiKeySource = $current.ApiKeySource
            Validation = $validation
            CurrentProcessUpdated = $true
            UserEnvironmentUpdated = $true
            VSCodeSettingsUpdated = $true
        }
    }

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
        foreach ($optionalKey in @("AWS_PROFILE", "AWS_DEFAULT_PROFILE", "AWS_CONFIG_FILE", "AWS_SHARED_CREDENTIALS_FILE", "AWS_BEARER_TOKEN_BEDROCK")) {
            if (-not $userEnvironment.ContainsKey($optionalKey)) {
                $userEnvironment[$optionalKey] = $null
            }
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

    $current = Set-SessionEnvironment -Profile $profileInfo.Name
    $awsEnvironment = @{}
    foreach ($property in $current.EnvironmentVariables.PSObject.Properties) {
        $awsEnvironment[$property.Name] = [string]$property.Value
    }

    $identity = Invoke-AwsCli -Arguments @("sts", "get-caller-identity", "--profile", $profileInfo.Profile) -EnvironmentVariables $awsEnvironment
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
    $null = Update-VSCodeSettings -Profile $profileInfo.Name

    return [PSCustomObject]@{
        ProfileAlias = $profileInfo.Name
        SourceProfile = $profileInfo.Profile
        AWSProfile = $profileInfo.Profile
        AuthMode = $profileInfo.AuthMode
        Identity = $identity
        CurrentProcessUpdated = $true
        UserEnvironmentUpdated = $true
        VSCodeSettingsUpdated = $true
    }
}
