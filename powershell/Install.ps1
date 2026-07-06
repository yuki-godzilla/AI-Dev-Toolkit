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

function New-VSCodeSettingsFromTemplate {
    param(
        [Parameter(Mandatory)]
        [string]$ToolkitRoot
    )

    $workspaceSettingsDir = Join-Path $ToolkitRoot ".vscode"
    $workspaceSettingsPath = Join-Path $workspaceSettingsDir "settings.json"
    $templatePath = Join-Path $ToolkitRoot "config\vscode-settings.json"

    if (-not (Test-Path -LiteralPath $workspaceSettingsDir)) {
        New-Item -ItemType Directory -Path $workspaceSettingsDir -Force | Out-Null
    }

    if (-not (Test-Path -LiteralPath $workspaceSettingsPath)) {
        $defaults = Get-Content -LiteralPath (Join-Path $ToolkitRoot "config\defaults.json") -Raw | ConvertFrom-Json
        $profiles = Get-Content -LiteralPath (Join-Path $ToolkitRoot "config\profiles\aws.json") -Raw | ConvertFrom-Json
        $models = Get-Content -LiteralPath (Join-Path $ToolkitRoot "config\models\$($defaults.provider).json") -Raw | ConvertFrom-Json
        $template = Get-Content -LiteralPath $templatePath -Raw | ConvertFrom-Json

        $profile = $profiles.$($defaults.profile)
        $model = $models.$($defaults.model)
        $envMap = @{}
        foreach ($property in $template.environmentVariables.PSObject.Properties) {
            $value = [string]$property.Value
            $value = $value.Replace("{profile}", [string]$profile.profile)
            $value = $value.Replace("{region}", [string]$profile.region)
            $value = $value.Replace("{model}", [string]$model.model)
            $envMap[$property.Name] = $value
        }

        $settings = [ordered]@{
            preferredLocation = $template.preferredLocation
            disableLoginPrompt = $template.disableLoginPrompt
            environmentVariables = $envMap
        }

        $settings | ConvertTo-Json -Depth 10 | Set-Content -LiteralPath $workspaceSettingsPath -Encoding utf8
    }
}

$repoRoot = Resolve-Path (Join-Path $PSScriptRoot "..")
$targetRoot = Join-Path ([Environment]::GetFolderPath("MyDocuments")) "PowerShell\Modules\AiDevToolkit"

if (Test-Path -LiteralPath $targetRoot) {
    Remove-Item -LiteralPath $targetRoot -Recurse -Force
}

New-Item -ItemType Directory -Path $targetRoot -Force | Out-Null

$copyItems = @("bin", "config", "docs", "examples", "assets", "vscode", "powershell", "AiDevToolkit.psm1", "README.md", "CHANGELOG.md", "CONTRIBUTING.md", "LICENSE")
foreach ($item in $copyItems) {
    Copy-Item -LiteralPath (Join-Path $repoRoot $item) -Destination (Join-Path $targetRoot $item) -Recurse -Force
}

[Environment]::SetEnvironmentVariable("AI_DEV_TOOLKIT_HOME", $targetRoot, "User")
[Environment]::SetEnvironmentVariable("AWS_PROFILE", "prod2-BA", "User")
[Environment]::SetEnvironmentVariable("AWS_REGION", "ap-northeast-1", "User")
[Environment]::SetEnvironmentVariable("CLAUDE_CODE_USE_BEDROCK", "1", "User")
[Environment]::SetEnvironmentVariable("ANTHROPIC_MODEL", "global.anthropic.claude-sonnet-5", "User")

$modulePath = Join-Path $targetRoot "AiDevToolkit.psm1"
Add-ProfileImport -Line "Import-Module AiDevToolkit -Force"
New-VSCodeSettingsFromTemplate -ToolkitRoot $repoRoot

Import-Module $modulePath -Force
Write-Host "AiDevToolkit installed to $targetRoot"
