function Get-VSCodeUserSettingsPath {
    [CmdletBinding()]
    param()

    $appData = [Environment]::GetFolderPath("ApplicationData")
    return Join-Path $appData "Code\User\settings.json"
}

function Get-JsoncStringEnd {
    param(
        [Parameter(Mandatory)]
        [string]$Text,

        [Parameter(Mandatory)]
        [int]$StartIndex
    )

    $index = $StartIndex + 1
    while ($index -lt $Text.Length) {
        if ($Text[$index] -eq '\') {
            $index += 2
            continue
        }

        if ($Text[$index] -eq '"') {
            return $index + 1
        }

        $index++
    }

    throw "Unterminated string literal in JSONC content."
}

function Skip-JsoncTrivia {
    param(
        [Parameter(Mandatory)]
        [string]$Text,

        [Parameter(Mandatory)]
        [int]$Index,

        [switch]$Capture
    )

    $current = $Index
    $captured = New-Object System.Text.StringBuilder

    while ($current -lt $Text.Length) {
        $char = $Text[$current]
        if ($char -match '\s') {
            if ($Capture) {
                [void]$captured.Append($char)
            }

            $current++
            continue
        }

        if ($char -eq ',') {
            $current++
            continue
        }

        if (($char -eq '/') -and ($current + 1 -lt $Text.Length)) {
            $next = $Text[$current + 1]
            if ($next -eq '/') {
                $start = $current
                $current += 2
                while (($current -lt $Text.Length) -and ($Text[$current] -ne "`n") -and ($Text[$current] -ne "`r")) {
                    $current++
                }

                if ($Capture) {
                    [void]$captured.Append($Text.Substring($start, $current - $start))
                }

                continue
            }

            if ($next -eq '*') {
                $start = $current
                $current += 2
                while (($current + 1 -lt $Text.Length) -and -not (($Text[$current] -eq '*') -and ($Text[$current + 1] -eq '/'))) {
                    $current++
                }

                if ($current + 1 -ge $Text.Length) {
                    throw "Unterminated block comment in JSONC content."
                }

                $current += 2
                if ($Capture) {
                    [void]$captured.Append($Text.Substring($start, $current - $start))
                }

                continue
            }
        }

        break
    }

    return @{
        Index = $current
        Trivia = $captured.ToString()
    }
}

function Get-JsoncRootObjectRange {
    param(
        [Parameter(Mandatory)]
        [string]$Text
    )

    $openIndex = $Text.IndexOf('{')
    if ($openIndex -lt 0) {
        throw "VS Code settings content does not contain a root object."
    }

    $depth = 0
    $index = $openIndex
    while ($index -lt $Text.Length) {
        $char = $Text[$index]
        if ($char -eq '"') {
            $index = Get-JsoncStringEnd -Text $Text -StartIndex $index
            continue
        }

        if (($char -eq '/') -and ($index + 1 -lt $Text.Length)) {
            $next = $Text[$index + 1]
            if ($next -eq '/') {
                $index += 2
                while (($index -lt $Text.Length) -and ($Text[$index] -ne "`n") -and ($Text[$index] -ne "`r")) {
                    $index++
                }

                continue
            }

            if ($next -eq '*') {
                $index += 2
                while (($index + 1 -lt $Text.Length) -and -not (($Text[$index] -eq '*') -and ($Text[$index + 1] -eq '/'))) {
                    $index++
                }

                if ($index + 1 -ge $Text.Length) {
                    throw "Unterminated block comment in JSONC content."
                }

                $index += 2
                continue
            }
        }

        if ($char -eq '{') {
            $depth++
        }
        elseif ($char -eq '}') {
            $depth--
            if ($depth -eq 0) {
                return @{
                    OpenIndex = $openIndex
                    CloseIndex = $index
                }
            }
        }

        $index++
    }

    throw "VS Code settings content does not contain a complete root object."
}

function Get-JsoncPropertyValueEnd {
    param(
        [Parameter(Mandatory)]
        [string]$Text,

        [Parameter(Mandatory)]
        [int]$StartIndex,

        [Parameter(Mandatory)]
        [int]$RootCloseIndex
    )

    $current = $StartIndex
    $braceDepth = 0
    $bracketDepth = 0

    while ($current -lt $RootCloseIndex) {
        $char = $Text[$current]
        if ($char -eq '"') {
            $current = Get-JsoncStringEnd -Text $Text -StartIndex $current
            continue
        }

        if (($char -eq '/') -and ($current + 1 -lt $Text.Length)) {
            $next = $Text[$current + 1]
            if ($next -eq '/') {
                $current += 2
                while (($current -lt $Text.Length) -and ($Text[$current] -ne "`n") -and ($Text[$current] -ne "`r")) {
                    $current++
                }

                continue
            }

            if ($next -eq '*') {
                $current += 2
                while (($current + 1 -lt $Text.Length) -and -not (($Text[$current] -eq '*') -and ($Text[$current + 1] -eq '/'))) {
                    $current++
                }

                if ($current + 1 -ge $Text.Length) {
                    throw "Unterminated block comment in JSONC content."
                }

                $current += 2
                continue
            }
        }

        if (($char -eq ',') -and ($braceDepth -eq 0) -and ($bracketDepth -eq 0)) {
            return $current
        }

        if (($char -eq '}') -and ($braceDepth -eq 0) -and ($bracketDepth -eq 0)) {
            return $current
        }

        switch ($char) {
            '{' { $braceDepth++ }
            '}' { $braceDepth-- }
            '[' { $bracketDepth++ }
            ']' { $bracketDepth-- }
        }

        $current++
    }

    return $RootCloseIndex
}

function Parse-JsoncTopLevelObject {
    param(
        [Parameter(Mandatory)]
        [string]$Text
    )

    $range = Get-JsoncRootObjectRange -Text $Text
    $items = @()
    $cursor = $range.OpenIndex + 1
    $closingTrivia = ""

    while ($cursor -lt $range.CloseIndex) {
        $skipped = Skip-JsoncTrivia -Text $Text -Index $cursor -Capture
        $cursor = $skipped.Index
        if ($cursor -ge $range.CloseIndex) {
            $closingTrivia = $skipped.Trivia
            break
        }

        if ($Text[$cursor] -ne '"') {
            throw "Unexpected token in VS Code settings near index $cursor."
        }

        $keyEnd = Get-JsoncStringEnd -Text $Text -StartIndex $cursor
        $key = $Text.Substring($cursor + 1, $keyEnd - $cursor - 2).Replace('\"', '"')

        $colonIndex = $keyEnd
        while ($colonIndex -lt $range.CloseIndex) {
            if ($Text[$colonIndex] -match '\s') {
                $colonIndex++
                continue
            }

            if ($Text[$colonIndex] -eq ':') {
                break
            }

            throw "Expected ':' after property '$key' in VS Code settings."
        }

        if ($colonIndex -ge $range.CloseIndex) {
            throw "Expected ':' after property '$key' in VS Code settings."
        }

        $valueEnd = Get-JsoncPropertyValueEnd -Text $Text -StartIndex ($colonIndex + 1) -RootCloseIndex $range.CloseIndex
        $rawProperty = $Text.Substring($cursor, $valueEnd - $cursor).TrimEnd()

        $items += [PSCustomObject]@{
            LeadingTrivia = $skipped.Trivia
            Key = $key
            RawProperty = $rawProperty
        }

        $cursor = $valueEnd
    }

    return @{
        Prefix = $Text.Substring(0, $range.OpenIndex + 1)
        Items = $items
        ClosingTrivia = $closingTrivia
        Suffix = $Text.Substring($range.CloseIndex)
    }
}

function Get-JsoncIndent {
    param(
        [Parameter(Mandatory)]
        [object[]]$Items,

        [Parameter(Mandatory)]
        [string]$Newline
    )

    foreach ($item in $Items) {
        $leadingTrivia = [string]$item.LeadingTrivia
        $parts = $leadingTrivia -split [regex]::Escape($Newline)
        $lastPart = $parts[-1]
        if ($lastPart -match '^[ \t]+$') {
            return $lastPart
        }
    }

    return "    "
}

function New-JsoncPropertyText {
    param(
        [Parameter(Mandatory)]
        [string]$Key,

        [Parameter(Mandatory)]
        [object]$Value,

        [Parameter(Mandatory)]
        [string]$Indent,

        [Parameter(Mandatory)]
        [string]$Newline
    )

    $json = $Value | ConvertTo-Json -Depth 20
    $lines = $json -split '\r?\n'
    if ($lines.Count -eq 1) {
        return '"' + $Key + '": ' + $lines[0]
    }

    $rendered = @()
    $rendered += ('"' + $Key + '": ' + $lines[0])
    foreach ($line in $lines[1..($lines.Count - 1)]) {
        $rendered += ($Indent + $line)
    }

    return ($rendered -join $Newline)
}

function Update-VSCodeUserSettings {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)]
        [hashtable]$Settings
    )

    $settingsPath = Get-VSCodeUserSettingsPath
    $settingsDir = Split-Path -Parent $settingsPath
    if (-not (Test-Path -LiteralPath $settingsDir)) {
        New-Item -ItemType Directory -Path $settingsDir -Force | Out-Null
    }

    $raw = if (Test-Path -LiteralPath $settingsPath) {
        Get-Content -LiteralPath $settingsPath -Raw -ErrorAction Stop
    }
    else {
        "{}"
    }

    if ([string]::IsNullOrWhiteSpace($raw)) {
        $raw = "{}"
    }

    $parsed = Parse-JsoncTopLevelObject -Text $raw
    $newline = if ($raw -match "`r`n") { "`r`n" } else { "`n" }
    $indent = Get-JsoncIndent -Items $parsed.Items -Newline $newline

    $managedKeys = [string[]]$Settings.Keys
    $keptItems = @($parsed.Items | Where-Object { $managedKeys -notcontains $_.Key })
    $managedItems = @()
    foreach ($key in $managedKeys) {
        $managedItems += [PSCustomObject]@{
            LeadingTrivia = $newline + $indent
            Key = $key
            RawProperty = New-JsoncPropertyText -Key $key -Value $Settings[$key] -Indent $indent -Newline $newline
        }
    }

    $allItems = @()
    $allItems += $keptItems
    $allItems += $managedItems

    $bodyBuilder = New-Object System.Text.StringBuilder
    for ($i = 0; $i -lt $allItems.Count; $i++) {
        if ($i -gt 0) {
            [void]$bodyBuilder.Append(',')
        }

        [void]$bodyBuilder.Append([string]$allItems[$i].LeadingTrivia)
        [void]$bodyBuilder.Append([string]$allItems[$i].RawProperty)
    }

    $closingTrivia = $parsed.ClosingTrivia
    if (($allItems.Count -gt 0) -and [string]::IsNullOrEmpty($closingTrivia)) {
        $closingTrivia = $newline
    }

    $updated = $parsed.Prefix + $bodyBuilder.ToString() + $closingTrivia + $parsed.Suffix
    Set-Content -LiteralPath $settingsPath -Value $updated -Encoding utf8 -ErrorAction Stop
    return $settingsPath
}
