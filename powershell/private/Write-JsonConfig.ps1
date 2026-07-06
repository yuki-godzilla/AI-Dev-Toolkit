function Write-JsonConfig {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)]
        [string]$RelativePath,

        [Parameter(Mandatory)]
        [hashtable]$Data
    )

    $configPath = Join-Path (Get-ToolkitRoot) ("config\" + $RelativePath)
    $json = $Data | ConvertTo-Json -Depth 10
    Set-Content -LiteralPath $configPath -Value $json -Encoding utf8
}
