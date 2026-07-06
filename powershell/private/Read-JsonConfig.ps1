function Read-JsonConfig {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)]
        [string]$RelativePath
    )

    $configPath = Join-Path (Get-ToolkitRoot) ("config\" + $RelativePath)
    if (-not (Test-Path -LiteralPath $configPath)) {
        throw "Configuration file not found: $configPath"
    }

    try {
        return Get-Content -LiteralPath $configPath -Raw -ErrorAction Stop | ConvertFrom-Json -AsHashtable
    }
    catch {
        throw "Failed to read configuration '$RelativePath': $($_.Exception.Message)"
    }
}
