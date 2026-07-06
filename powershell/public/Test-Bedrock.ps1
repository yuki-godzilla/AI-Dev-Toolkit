function Test-Bedrock {
    [CmdletBinding()]
    param(
        [string]$Profile,
        [string]$Model
    )

    $current = Set-SessionEnvironment -Provider "bedrock" -Profile $Profile -Model $Model
    Write-ToolkitLog -Message "Testing Bedrock connectivity for profile '$($current.AWSProfile)'"

    $stsOutput = Invoke-AwsCli -Arguments @("sts", "get-caller-identity", "--profile", $current.AWSProfile)

    $bedrockOk = $true
    try {
        $null = Invoke-AwsCli -Arguments @("bedrock", "list-foundation-models", "--region", $current.Region, "--profile", $current.AWSProfile)
    }
    catch {
        $bedrockOk = $false
        Write-ToolkitLog -Level "WARN" -Message "Bedrock model listing failed. Check account permissions or region configuration."
    }

    return [PSCustomObject]@{
        AWSIdentityVerified = [bool]$stsOutput
        BedrockListModelsSucceeded = $bedrockOk
        Region = $current.Region
        ModelId = $current.ModelId
    }
}
