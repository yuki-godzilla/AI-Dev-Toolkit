function Get-ManagedAwsProfileContext {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)]
        [hashtable]$ProfileInfo,

        [switch]$EnsureStateRoot
    )

    $stateRoot = Get-ToolkitStateRoot -EnsureExists:$EnsureStateRoot
    $awsStateRoot = Join-Path $stateRoot "aws"
    if ($EnsureStateRoot -and (-not (Test-Path -LiteralPath $awsStateRoot))) {
        New-Item -ItemType Directory -Path $awsStateRoot -Force | Out-Null
    }

    $managedProfileName = "toolkit-{0}" -f $ProfileInfo.Name
    $sessionsPath = Join-Path $awsStateRoot "sessions.json"
    $credentialsPath = Join-Path $awsStateRoot "credentials"
    $configPath = Join-Path $awsStateRoot "config"

    $sessions = @{}
    if (Test-Path -LiteralPath $sessionsPath) {
        try {
            $sessions = Get-Content -LiteralPath $sessionsPath -Raw -ErrorAction Stop | ConvertFrom-Json -AsHashtable
        }
        catch {
            throw "Failed to read managed AWS session cache '$sessionsPath': $($_.Exception.Message)"
        }
    }

    $sessionRecord = $null
    $expiresAt = $null
    if ($sessions.ContainsKey($managedProfileName)) {
        $sessionRecord = $sessions[$managedProfileName]
        if ($sessionRecord.expiration) {
            try {
                $expiresAt = [DateTimeOffset]::Parse([string]$sessionRecord.expiration)
            }
            catch {
                $expiresAt = $null
            }
        }
    }

    $hasCredentialFiles = (Test-Path -LiteralPath $credentialsPath) -and (Test-Path -LiteralPath $configPath)
    $isValid = $false
    if ($sessionRecord -and $expiresAt) {
        $isValid = $hasCredentialFiles -and ($expiresAt -gt [DateTimeOffset]::UtcNow.AddMinutes(5))
    }

    return @{
        ManagedProfileName = $managedProfileName
        SessionsPath = $sessionsPath
        CredentialsPath = $credentialsPath
        ConfigPath = $configPath
        SessionRecord = $sessionRecord
        ExpiresAt = $expiresAt
        HasValidSession = $isValid
        AuthMode = [string]$ProfileInfo.AuthMode
    }
}
