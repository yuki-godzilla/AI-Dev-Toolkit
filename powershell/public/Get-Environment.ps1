function Get-Environment {
    [CmdletBinding()]
    param()

    $provider = if ($env:AI_PROVIDER) { $env:AI_PROVIDER } else { (Get-DefaultConfig).provider }
    $profileAlias = if ($env:AI_PROFILE_ALIAS) { $env:AI_PROFILE_ALIAS } else { (Get-DefaultConfig).profile }
    $modelAlias = if ($env:AI_MODEL_ALIAS) { $env:AI_MODEL_ALIAS } else { (Get-DefaultConfig).model }

    $providerModels = Read-JsonConfig -RelativePath "models\$provider.json"
    foreach ($entry in $providerModels.GetEnumerator()) {
        if ($entry.Value.model -eq $env:ANTHROPIC_MODEL) {
            $modelAlias = $entry.Key
            break
        }
    }

    $current = Set-SessionEnvironment -Provider $provider -Profile $profileAlias -Model $modelAlias -AllowUnauthenticated
    return $current
}
