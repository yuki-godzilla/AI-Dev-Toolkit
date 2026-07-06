$ErrorActionPreference = "Stop"

$modulePath = Join-Path $PSScriptRoot "..\..\powershell\AiDevToolkit.psm1"
Import-Module $modulePath -Force

$profiles = Get-Profiles
if (-not ($profiles | Where-Object { $_.Alias -eq "prod2-BA" })) {
    throw "prod2-BA profile alias was not found."
}

$models = Get-Models
if (-not ($models | Where-Object { $_.Alias -eq "sonnet5" })) {
    throw "sonnet5 model alias was not found."
}

$envInfo = Set-Environment
if ($envInfo.AWSProfile -ne "prod2-BA") {
    throw "Expected default AWS profile to be prod2-BA."
}

Write-Host "PowerShell smoke tests passed."
