function Get-ToolkitEnvironmentSnapshot {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)]
        [ValidateSet("Process", "User")]
        [string]$Scope
    )

    $target = [System.EnvironmentVariableTarget]::$Scope
    $timestampName = if ($Scope -eq "Process") { "AI_PROCESS_ENV_UPDATED_AT" } else { "AI_USER_ENV_UPDATED_AT" }
    $updatedAtRaw = [System.Environment]::GetEnvironmentVariable($timestampName, $target)
    $updatedAt = $null
    if (-not [string]::IsNullOrWhiteSpace($updatedAtRaw)) {
        try {
            $updatedAt = [DateTimeOffset]::Parse([string]$updatedAtRaw)
        }
        catch {
            $updatedAt = $null
        }
    }

    return [PSCustomObject]@{
        Scope = $Scope
        Provider = [System.Environment]::GetEnvironmentVariable("AI_PROVIDER", $target)
        ProfileAlias = [System.Environment]::GetEnvironmentVariable("AI_PROFILE_ALIAS", $target)
        ModelAlias = [System.Environment]::GetEnvironmentVariable("AI_MODEL_ALIAS", $target)
        AnthropicModel = [System.Environment]::GetEnvironmentVariable("ANTHROPIC_MODEL", $target)
        UpdatedAt = $updatedAt
        HasToolkitSelection = -not [string]::IsNullOrWhiteSpace(
            [System.Environment]::GetEnvironmentVariable("AI_PROFILE_ALIAS", $target)
        )
    }
}
