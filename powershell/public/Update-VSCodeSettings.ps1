function Update-VSCodeSettings {
    [CmdletBinding()]
    param(
        [string]$Provider,
        [string]$Profile,
        [string]$Model
    )

    $resolvedSettings = Get-ResolvedVSCodeSettings -Provider $Provider -Profile $Profile -Model $Model
    $settingsPath = Update-VSCodeUserSettings -Settings $resolvedSettings

    Write-ToolkitLog -Message "VS Code User Settings updated at '$settingsPath'"
    return [PSCustomObject]@{
        Path = $settingsPath
        Settings = [PSCustomObject]$resolvedSettings
    }
}
