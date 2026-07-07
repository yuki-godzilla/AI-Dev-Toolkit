function Get-Environment {
    [CmdletBinding()]
    param(
        [ValidateSet("Auto", "Process", "User", "Default")]
        [string]$Source = "Auto"
    )

    $defaults = Get-DefaultConfig
    $processSnapshot = Get-ToolkitEnvironmentSnapshot -Scope Process
    $userSnapshot = Get-ToolkitEnvironmentSnapshot -Scope User

    $selectedSource = $Source
    if ($Source -eq "Auto") {
        if ($processSnapshot.UpdatedAt -and $userSnapshot.UpdatedAt) {
            $selectedSource = if ($processSnapshot.UpdatedAt -ge $userSnapshot.UpdatedAt) { "Process" } else { "User" }
        }
        elseif ($processSnapshot.UpdatedAt) {
            $selectedSource = "Process"
        }
        elseif ($userSnapshot.UpdatedAt) {
            $selectedSource = "User"
        }
        elseif ($processSnapshot.HasToolkitSelection) {
            $selectedSource = "Process"
        }
        elseif ($userSnapshot.HasToolkitSelection) {
            $selectedSource = "User"
        }
        else {
            $selectedSource = "Default"
        }
    }

    $selection = switch ($selectedSource) {
        "Process" { $processSnapshot }
        "User" { $userSnapshot }
        default {
            [PSCustomObject]@{
                Provider = $defaults.provider
                ProfileAlias = $defaults.profile
                ModelAlias = $defaults.model
                AnthropicModel = $null
            }
        }
    }

    $provider = if ($selection.Provider) { [string]$selection.Provider } else { [string]$defaults.provider }
    $profileAlias = if ($selection.ProfileAlias) { [string]$selection.ProfileAlias } else { [string]$defaults.profile }
    $modelAlias = if ($selection.ModelAlias) { [string]$selection.ModelAlias } else { [string]$defaults.model }

    if ($selection.AnthropicModel) {
        $providerModels = Read-JsonConfig -RelativePath "models\$provider.json"
        foreach ($entry in $providerModels.GetEnumerator()) {
            if ($entry.Value.model -eq $selection.AnthropicModel) {
                $modelAlias = $entry.Key
                break
            }
        }
    }

    $current = Set-SessionEnvironment -Provider $provider -Profile $profileAlias -Model $modelAlias -AllowUnauthenticated
    $current | Add-Member -NotePropertyName EnvironmentSource -NotePropertyValue $selectedSource
    $current | Add-Member -NotePropertyName ProcessEnvironmentUpdatedAt -NotePropertyValue $processSnapshot.UpdatedAt
    $current | Add-Member -NotePropertyName UserEnvironmentUpdatedAt -NotePropertyValue $userSnapshot.UpdatedAt
    $current | Add-Member -NotePropertyName UserProfileAlias -NotePropertyValue $userSnapshot.ProfileAlias
    return $current
}
