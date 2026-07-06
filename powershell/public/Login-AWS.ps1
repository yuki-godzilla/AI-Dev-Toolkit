function Login-AWS {
    [CmdletBinding()]
    param(
        [string]$Profile
    )

    $profileInfo = Resolve-ProfileConfig -Name $Profile
    Write-ToolkitLog -Message "Authenticating with AWS profile '$($profileInfo.Profile)'"
    Invoke-AwsCli -Arguments @("sts", "get-caller-identity", "--profile", $profileInfo.Profile)
}
