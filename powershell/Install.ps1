[CmdletBinding()]
param()

$ErrorActionPreference = "Stop"

function Add-ProfileImport {
    param(
        [Parameter(Mandatory)]
        [string]$Line
    )

    if (-not (Test-Path -LiteralPath $PROFILE)) {
        $profileDir = Split-Path -Parent $PROFILE
        New-Item -ItemType Directory -Path $profileDir -Force | Out-Null
        New-Item -ItemType File -Path $PROFILE -Force | Out-Null
    }

    $existing = Get-Content -LiteralPath $PROFILE -Raw
    if ($existing -notmatch [regex]::Escape($Line)) {
        Add-Content -LiteralPath $PROFILE -Value "`r`n$Line`r`n"
    }
}

$repoRoot = Resolve-Path (Join-Path $PSScriptRoot "..")
$targetRoot = Join-Path ([Environment]::GetFolderPath("MyDocuments")) "PowerShell\Modules\AiDevToolkit"

if (Test-Path -LiteralPath $targetRoot) {
    Remove-Item -LiteralPath $targetRoot -Recurse -Force
}

New-Item -ItemType Directory -Path $targetRoot -Force | Out-Null

$copyItems = @("bin", "config", "docs", "examples", "assets", "vscode", "scripts", "powershell", "AiDevToolkit.psm1", "README.md", "CHANGELOG.md", "CONTRIBUTING.md", "LICENSE")
foreach ($item in $copyItems) {
    Copy-Item -LiteralPath (Join-Path $repoRoot $item) -Destination (Join-Path $targetRoot $item) -Recurse -Force
}

[Environment]::SetEnvironmentVariable("AI_DEV_TOOLKIT_HOME", $targetRoot, "User")

$modulePath = Join-Path $targetRoot "AiDevToolkit.psm1"
Add-ProfileImport -Line "Import-Module AiDevToolkit -Force"

Import-Module $modulePath -Force
$null = Set-Default
$null = Update-VSCodeSettings
Write-Host "AiDevToolkit installed to $targetRoot"
