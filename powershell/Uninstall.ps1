[CmdletBinding()]
param()

$ErrorActionPreference = "Stop"

$targetRoot = Join-Path ([Environment]::GetFolderPath("MyDocuments")) "PowerShell\Modules\AiDevToolkit"
if (Test-Path -LiteralPath $targetRoot) {
    Remove-Item -LiteralPath $targetRoot -Recurse -Force
}

[Environment]::SetEnvironmentVariable("AI_DEV_TOOLKIT_HOME", $null, "User")

if (Test-Path -LiteralPath $PROFILE) {
    $importLine = [regex]::Escape("Import-Module AiDevToolkit -Force")
    $modulePath = [regex]::Escape((Join-Path $targetRoot "AiDevToolkit.psm1"))
    $updated = Get-Content -LiteralPath $PROFILE | Where-Object { $_ -notmatch $modulePath -and $_ -notmatch $importLine }
    Set-Content -LiteralPath $PROFILE -Value $updated -Encoding utf8
}

Write-Host "AiDevToolkit uninstalled."
