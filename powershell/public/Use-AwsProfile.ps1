function Use-AwsProfile {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)]
        [string]$Profile
    )

    $current = Set-SessionEnvironment -Profile $Profile
    Write-ToolkitLog -Message "Session AWS profile set to '$($current.AWSProfile)' in region '$($current.Region)'"
    return $current
}
