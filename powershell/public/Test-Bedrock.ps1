function Test-Bedrock {
    [CmdletBinding()]
    param(
        [string]$Profile,
        [string]$Model
    )

    $current = Set-SessionEnvironment -Provider "bedrock" -Profile $Profile -Model $Model
    Write-ToolkitLog -Message "Testing Bedrock connectivity for profile '$($current.AWSProfile)'"

    $awsArguments = @()
    if ($current.AuthMode -ne "bedrock-api-key") {
        $awsArguments += @("--profile", $current.AWSProfile)
    }

    $awsEnvironment = @{}
    foreach ($property in $current.EnvironmentVariables.PSObject.Properties) {
        $awsEnvironment[$property.Name] = [string]$property.Value
    }

    $stsOutput = $null
    if ($current.AuthMode -ne "bedrock-api-key") {
        $stsOutput = Invoke-AwsCli -Arguments (@("sts", "get-caller-identity") + $awsArguments) -EnvironmentVariables $awsEnvironment
    }

    $bedrockOk = $true
    try {
        $null = Invoke-AwsCli -Arguments (@("bedrock", "list-foundation-models", "--region", $current.Region) + $awsArguments) -EnvironmentVariables $awsEnvironment
    }
    catch {
        $bedrockOk = $false
        Write-ToolkitLog -Level "WARN" -Message "Bedrock model listing failed. Check account permissions or region configuration."
    }

    return [PSCustomObject]@{
        AWSIdentityVerified = if ($current.AuthMode -eq "bedrock-api-key") { $null } else { [bool]$stsOutput }
        BedrockListModelsSucceeded = $bedrockOk
        Region = $current.Region
        ModelId = $current.ModelId
        AuthMode = $current.AuthMode
    }
}
