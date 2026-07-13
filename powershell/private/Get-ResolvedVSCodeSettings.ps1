function Get-ResolvedVSCodeSettings {
    [CmdletBinding()]
    param(
        [string]$Provider,
        [string]$Profile,
        [string]$Model
    )

    $resolved = Get-ResolvedEnvironment -Provider $Provider -Profile $Profile -Model $Model
    $template = Read-JsonConfig -RelativePath "vscode-settings.json"
    $claudeCodeModel = if ($resolved.ProfileInfo.AuthMode -in @("bedrock-api-key", "direct")) {
        $resolved.ModelInfo.Model
    }
    else {
        $resolved.ModelInfo.VSCodeModel
    }

    $environmentVariables = @()
    foreach ($entry in $template["claudeCode.environmentVariables"]) {
        $value = [string]$entry.value
        $value = $value.Replace('${profile}', [string]$resolved.ProfileInfo.Profile)
        $value = $value.Replace('${awsProfile}', [string]$resolved.EnvironmentVariables.AWS_PROFILE)
        $value = $value.Replace('${region}', [string]$resolved.ProfileInfo.Region)
        $value = $value.Replace('${claudeCodeModel}', [string]$claudeCodeModel)
        $value = $value.Replace('${awsConfigFile}', [string]($resolved.EnvironmentVariables["AWS_CONFIG_FILE"]))
        $value = $value.Replace('${awsSharedCredentialsFile}', [string]($resolved.EnvironmentVariables["AWS_SHARED_CREDENTIALS_FILE"]))
        $value = $value.Replace('${awsBearerTokenBedrock}', [string]($resolved.EnvironmentVariables["AWS_BEARER_TOKEN_BEDROCK"]))

        if ([string]::IsNullOrWhiteSpace($value)) {
            continue
        }

        $environmentVariables += [ordered]@{
            name = [string]$entry.name
            value = $value
        }
    }

    return [ordered]@{
        "claudeCode.disableLoginPrompt" = [bool]$template["claudeCode.disableLoginPrompt"]
        "claudeCode.preferredLocation" = [string]$template["claudeCode.preferredLocation"]
        "claudeCode.environmentVariables" = $environmentVariables
    }
}
