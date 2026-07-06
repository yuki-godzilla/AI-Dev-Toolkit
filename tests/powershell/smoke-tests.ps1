$ErrorActionPreference = "Stop"

$modulePath = Join-Path $PSScriptRoot "..\..\powershell\AiDevToolkit.psm1"
Import-Module $modulePath -Force

$profiles = Get-Profiles
if (-not ($profiles | Where-Object { $_.Alias -eq "prod2-BA" })) {
    throw "prod2-BA profile alias was not found."
}
if (-not ($profiles | Where-Object { $_.Alias -eq "Home-ADP" -and $_.AuthMode -eq "bedrock-api-key" })) {
    throw "Home-ADP API key profile alias was not found."
}

$models = Get-Models
if (-not ($models | Where-Object { $_.Alias -eq "sonnet5" })) {
    throw "sonnet5 model alias was not found."
}

$envInfo = Set-Environment
if ($envInfo.SourceAWSProfile -ne "prod2-BA") {
    throw "Expected default source AWS profile to be prod2-BA."
}

$apiKeyEnvInfo = Set-Environment -Profile Home-ADP
if ($apiKeyEnvInfo.AuthMode -ne "bedrock-api-key") {
    throw "Expected Home-ADP to use bedrock-api-key auth."
}
if ([string]::IsNullOrWhiteSpace([string]$apiKeyEnvInfo.EnvironmentVariables.AWS_BEARER_TOKEN_BEDROCK)) {
    throw "Expected Home-ADP to resolve AWS_BEARER_TOKEN_BEDROCK."
}

Write-Host "PowerShell smoke tests passed."
