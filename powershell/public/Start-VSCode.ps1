function Start-VSCode {
    [CmdletBinding()]
    param(
        [string]$Provider,
        [string]$Profile,
        [string]$Model,
        [switch]$Restart
    )

    $null = Update-VSCodeSettings -Provider $Provider -Profile $Profile -Model $Model
    $current = Set-SessionEnvironment -Provider $Provider -Profile $Profile -Model $Model

    if (-not (Test-CommandExists -Name "code")) {
        throw "VS Code CLI was not found on PATH."
    }

    $existingCodeProcesses = @(Get-Process -Name "Code" -ErrorAction SilentlyContinue)
    if ($existingCodeProcesses.Count -gt 0) {
        if (-not $Restart) {
            throw "VS Code is already running. Existing Code.exe processes keep their current environment, so profile/auth changes may not apply. Close VS Code and rerun Start-VSCode, or run Start-VSCode -Restart."
        }

        Write-ToolkitLog -Message "Stopping existing VS Code processes so the new profile environment is applied"
        $existingCodeProcesses | Stop-Process -Force
        Start-Sleep -Seconds 1
    }

    Write-ToolkitLog -Message "Starting VS Code with profile '$($current.AWSProfile)'"
    # Start after the old Code.exe processes are gone so Claude Code inherits the updated environment.
    & code --new-window .
}
