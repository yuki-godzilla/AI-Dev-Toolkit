function Get-BedrockApiKeyContext {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)]
        [hashtable]$ProfileInfo
    )

    $csvPath = [string]$ProfileInfo.ApiKeyCsvPath
    if ([string]::IsNullOrWhiteSpace($csvPath)) {
        throw "Profile '$($ProfileInfo.Name)' does not define 'apiKeyCsvPath'."
    }

    $resolvedPath = if ([System.IO.Path]::IsPathRooted($csvPath)) {
        $csvPath
    }
    else {
        Join-Path (Get-ToolkitRoot) $csvPath
    }

    if (-not (Test-Path -LiteralPath $resolvedPath)) {
        throw "Bedrock API key CSV was not found: $resolvedPath"
    }

    try {
        $rows = @(Import-Csv -LiteralPath $resolvedPath)
    }
    catch {
        throw "Failed to read Bedrock API key CSV '$resolvedPath': $($_.Exception.Message)"
    }

    if ($rows.Count -lt 1) {
        throw "Bedrock API key CSV '$resolvedPath' did not contain any rows."
    }

    $selectedRow = $null
    if (-not [string]::IsNullOrWhiteSpace([string]$ProfileInfo.ApiKeyName)) {
        $selectedRow = $rows | Where-Object { [string]$_.'API key name' -eq [string]$ProfileInfo.ApiKeyName } | Select-Object -First 1
        if ($null -eq $selectedRow) {
            throw "Bedrock API key '$($ProfileInfo.ApiKeyName)' was not found in '$resolvedPath'."
        }
    }
    else {
        $selectedRow = $rows[0]
    }

    $apiKey = [string]$selectedRow.'API key'
    if ([string]::IsNullOrWhiteSpace($apiKey)) {
        throw "Bedrock API key CSV '$resolvedPath' did not contain a usable 'API key' value."
    }

    return @{
        Path = $resolvedPath
        ApiKeyName = [string]$selectedRow.'API key name'
        ApiKey = $apiKey
    }
}
