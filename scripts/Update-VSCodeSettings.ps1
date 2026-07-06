[CmdletBinding()]
param(
    [string]$Provider,
    [string]$Profile,
    [string]$Model
)

$modulePath = Join-Path $PSScriptRoot "..\AiDevToolkit.psm1"
Import-Module $modulePath -Force
Update-VSCodeSettings -Provider $Provider -Profile $Profile -Model $Model
