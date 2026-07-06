Import-Module AiDevToolkit -ErrorAction Stop

$envInfo = Set-Environment
Write-Host "Using model: $($envInfo.ModelId)"
Test-Bedrock
