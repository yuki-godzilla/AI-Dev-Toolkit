function Get-Environment {
    [CmdletBinding()]
    param()

    $provider = if ($env:AI_PROVIDER) { $env:AI_PROVIDER } else { (Get-DefaultConfig).provider }
    $profileAlias = (Get-DefaultConfig).profile
    $modelAlias = (Get-DefaultConfig).model

    $profiles = Read-JsonConfig -RelativePath "profiles\aws.json"
    foreach ($entry in $profiles.GetEnumerator()) {
        if ($entry.Value.profile -eq $env:AWS_PROFILE) {
            $profileAlias = $entry.Key
            break
        }
    }

    $providerModels = Read-JsonConfig -RelativePath "models\$provider.json"
    foreach ($entry in $providerModels.GetEnumerator()) {
        if ($entry.Value.model -eq $env:ANTHROPIC_MODEL) {
            $modelAlias = $entry.Key
            break
        }
    }

    $current = Set-SessionEnvironment -Provider $provider -Profile $profileAlias -Model $modelAlias
    return $current
}
