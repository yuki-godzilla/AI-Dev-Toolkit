function Get-ToolkitStateRoot {
    [CmdletBinding()]
    param(
        [switch]$EnsureExists
    )

    $stateRoot = Join-Path (Get-ToolkitRoot) ".state"
    if ($EnsureExists -and (-not (Test-Path -LiteralPath $stateRoot))) {
        New-Item -ItemType Directory -Path $stateRoot -Force | Out-Null
    }

    return $stateRoot
}
