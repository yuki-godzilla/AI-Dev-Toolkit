function Set-Environment {
    [CmdletBinding()]
    param(
        [string]$Provider,
        [string]$Profile,
        [string]$Model
    )

    $current = Set-SessionEnvironment -Provider $Provider -Profile $Profile -Model $Model
    Write-ToolkitLog -Message "Environment set for provider '$($current.Provider)', profile '$($current.AWSProfile)', model '$($current.ModelId)'"
    return $current
}
