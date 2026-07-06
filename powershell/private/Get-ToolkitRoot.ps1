function Get-ToolkitRoot {
    [CmdletBinding()]
    param()

    if ($env:AI_DEV_TOOLKIT_HOME -and (Test-Path -LiteralPath $env:AI_DEV_TOOLKIT_HOME)) {
        return (Resolve-Path -LiteralPath $env:AI_DEV_TOOLKIT_HOME).Path
    }

    $rootCandidate = Resolve-Path -LiteralPath (Join-Path $script:ModuleRoot "..")
    return $rootCandidate.Path
}
