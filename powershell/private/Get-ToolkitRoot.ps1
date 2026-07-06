function Get-ToolkitRoot {
    [CmdletBinding()]
    param()

    $rootCandidate = Resolve-Path -LiteralPath (Join-Path $script:ModuleRoot "..")
    return $rootCandidate.Path
}
