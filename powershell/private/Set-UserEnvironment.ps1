function Set-UserEnvironment {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)]
        [hashtable]$Values
    )

    foreach ($key in $Values.Keys) {
        $value = $Values[$key]
        if ($null -eq $value -or [string]::IsNullOrWhiteSpace([string]$value)) {
            [System.Environment]::SetEnvironmentVariable($key, $null, "User")
            continue
        }

        [System.Environment]::SetEnvironmentVariable($key, [string]$value, "User")
    }

    [System.Environment]::SetEnvironmentVariable("AI_USER_ENV_UPDATED_AT", [DateTimeOffset]::UtcNow.ToString("o"), "User")
}
