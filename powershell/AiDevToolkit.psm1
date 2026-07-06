$script:ModuleRoot = Split-Path -Parent $PSCommandPath

$privateScripts = Get-ChildItem -Path (Join-Path $script:ModuleRoot "private") -Filter "*.ps1" -ErrorAction Stop
foreach ($scriptFile in $privateScripts) {
    . $scriptFile.FullName
}

$publicScripts = Get-ChildItem -Path (Join-Path $script:ModuleRoot "public") -Filter "*.ps1" -ErrorAction Stop
foreach ($scriptFile in $publicScripts) {
    . $scriptFile.FullName
}

Export-ModuleMember -Function $publicScripts.BaseName
