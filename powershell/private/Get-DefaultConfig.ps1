function Get-DefaultConfig {
    [CmdletBinding()]
    param()

    return Read-JsonConfig -RelativePath "defaults.json"
}
