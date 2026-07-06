function Start-VSCode {
    [CmdletBinding()]
    param(
        [string]$Provider,
        [string]$Profile,
        [string]$Model
    )

    $null = Update-VSCodeSettings -Provider $Provider -Profile $Profile -Model $Model
    $current = Set-SessionEnvironment -Provider $Provider -Profile $Profile -Model $Model

    if (-not (Test-CommandExists -Name "code")) {
        throw "VS Code CLI was not found on PATH."
    }

    Write-ToolkitLog -Message "Starting VS Code with profile '$($current.AWSProfile)'"
    & code .
}
