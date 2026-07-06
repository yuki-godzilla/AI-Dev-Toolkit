function Start-Claude {
    [CmdletBinding()]
    param(
        [string]$Provider,
        [string]$Profile,
        [string]$Model
    )

    $current = Set-SessionEnvironment -Provider $Provider -Profile $Profile -Model $Model

    if (-not (Test-CommandExists -Name "claude")) {
        throw "Claude Code CLI was not found on PATH."
    }

    Write-ToolkitLog -Message "Starting Claude Code with $($current.ModelDisplayName) on $($current.ProviderDisplayName)"
    & claude
}
