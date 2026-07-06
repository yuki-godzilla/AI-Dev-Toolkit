function Use-Model {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)]
        [string]$Model,

        [string]$Provider
    )

    $current = Set-SessionEnvironment -Provider $Provider -Model $Model
    Write-ToolkitLog -Message "Session model set to '$($current.ModelDisplayName)'"
    return $current
}
