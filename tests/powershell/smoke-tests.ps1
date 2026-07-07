$ErrorActionPreference = "Stop"

$modulePath = Join-Path $PSScriptRoot "..\..\powershell\AiDevToolkit.psm1"
Import-Module $modulePath -Force

$profiles = Get-Profiles
if (-not ($profiles | Where-Object { $_.Alias -eq "prod2-BA" })) {
    throw "prod2-BA profile alias was not found."
}
if (-not ($profiles | Where-Object { $_.Alias -eq "Home-ADP-API" -and $_.AuthMode -eq "bedrock-api-key" })) {
    throw "Home-ADP-API API key profile alias was not found."
}
if (-not ($profiles | Where-Object { $_.Alias -eq "Home-ADP-IAM" -and $_.AuthMode -eq "direct" })) {
    throw "Home-ADP-IAM direct credentials profile alias was not found."
}

$models = Get-Models
if (-not ($models | Where-Object { $_.Alias -eq "sonnet5" })) {
    throw "sonnet5 model alias was not found."
}

$envInfo = Set-Environment
if ($envInfo.SourceAWSProfile -ne "prod2-BA") {
    throw "Expected default source AWS profile to be prod2-BA."
}

$apiKeyEnvInfo = Set-Environment -Profile Home-ADP-API
if ($apiKeyEnvInfo.AuthMode -ne "bedrock-api-key") {
    throw "Expected Home-ADP-API to use bedrock-api-key auth."
}
if ([string]::IsNullOrWhiteSpace([string]$apiKeyEnvInfo.EnvironmentVariables.AWS_BEARER_TOKEN_BEDROCK)) {
    throw "Expected Home-ADP-API to resolve AWS_BEARER_TOKEN_BEDROCK."
}

$iamEnvInfo = Set-Environment -Profile Home-ADP-IAM
if ($iamEnvInfo.AuthMode -ne "direct") {
    throw "Expected Home-ADP-IAM to use direct auth."
}
if ($iamEnvInfo.SourceAWSProfile -ne "home-adp-dev") {
    throw "Expected Home-ADP-IAM to resolve AWS profile 'home-adp-dev'."
}

Write-Host "PowerShell smoke tests passed."
