function Update-ManagedAwsSession {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)]
        [hashtable]$ProfileInfo
    )

    $managedContext = Get-ManagedAwsProfileContext -ProfileInfo $ProfileInfo -EnsureStateRoot
    $sourceAwsRoot = Join-Path $env:USERPROFILE ".aws"
    $sourceConfigPath = Join-Path $sourceAwsRoot "config"
    $sourceCredentialsPath = Join-Path $sourceAwsRoot "credentials"
    $sourceProfileEnvironment = @{
        AWS_PROFILE = $null
        AWS_DEFAULT_PROFILE = $null
        AWS_CONFIG_FILE = $sourceConfigPath
        AWS_SHARED_CREDENTIALS_FILE = $sourceCredentialsPath
        AWS_ACCESS_KEY_ID = $null
        AWS_SECRET_ACCESS_KEY = $null
        AWS_SESSION_TOKEN = $null
        AWS_REGION = $ProfileInfo.Region
        AWS_DEFAULT_REGION = $ProfileInfo.Region
        AWS_SDK_LOAD_CONFIG = "1"
    }

    $exportJson = Invoke-AwsCli -Arguments @(
        "configure", "export-credentials",
        "--profile", $ProfileInfo.Profile,
        "--format", "process",
        "--no-cli-pager"
    ) -EnvironmentVariables $sourceProfileEnvironment

    try {
        $credentialSet = $exportJson | ConvertFrom-Json -ErrorAction Stop
    }
    catch {
        throw "Failed to parse exported AWS credentials for profile '$($ProfileInfo.Profile)': $($_.Exception.Message)"
    }

    if (-not $credentialSet.AccessKeyId -or -not $credentialSet.SecretAccessKey -or -not $credentialSet.SessionToken) {
        throw "Exported AWS credentials for profile '$($ProfileInfo.Profile)' were incomplete."
    }

    $sessions = @{}
    if (Test-Path -LiteralPath $managedContext.SessionsPath) {
        $sessions = Get-Content -LiteralPath $managedContext.SessionsPath -Raw | ConvertFrom-Json -AsHashtable
    }

    $sessions[$managedContext.ManagedProfileName] = [ordered]@{
        sourceProfile = $ProfileInfo.Profile
        region = $ProfileInfo.Region
        accessKeyId = [string]$credentialSet.AccessKeyId
        secretAccessKey = [string]$credentialSet.SecretAccessKey
        sessionToken = [string]$credentialSet.SessionToken
        expiration = [string]$credentialSet.Expiration
        updatedAt = [DateTimeOffset]::UtcNow.ToString("o")
    }

    $sessions | ConvertTo-Json -Depth 10 | Set-Content -LiteralPath $managedContext.SessionsPath -Encoding utf8

    $credentialLines = New-Object System.Collections.Generic.List[string]
    $configLines = New-Object System.Collections.Generic.List[string]
    foreach ($entry in $sessions.GetEnumerator() | Sort-Object Name) {
        $profileName = [string]$entry.Key
        $record = $entry.Value

        $credentialLines.Add("[$profileName]") | Out-Null
        $credentialLines.Add("aws_access_key_id = $($record.accessKeyId)") | Out-Null
        $credentialLines.Add("aws_secret_access_key = $($record.secretAccessKey)") | Out-Null
        $credentialLines.Add("aws_session_token = $($record.sessionToken)") | Out-Null
        $credentialLines.Add("") | Out-Null

        $configLines.Add("[profile $profileName]") | Out-Null
        $configLines.Add("region = $($record.region)") | Out-Null
        $configLines.Add("output = json") | Out-Null
        $configLines.Add("") | Out-Null
    }

    [System.IO.File]::WriteAllLines($managedContext.CredentialsPath, $credentialLines)
    [System.IO.File]::WriteAllLines($managedContext.ConfigPath, $configLines)

    return Get-ManagedAwsProfileContext -ProfileInfo $ProfileInfo
}
