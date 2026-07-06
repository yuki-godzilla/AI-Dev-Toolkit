function Invoke-AwsCli {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)]
        [string[]]$Arguments,

        [hashtable]$EnvironmentVariables
    )

    if (-not (Test-CommandExists -Name "aws")) {
        throw "AWS CLI was not found on PATH."
    }

    $previousValues = @{}
    try {
        if ($EnvironmentVariables) {
            foreach ($entry in $EnvironmentVariables.GetEnumerator()) {
                $previousValues[$entry.Key] = [System.Environment]::GetEnvironmentVariable($entry.Key, "Process")
                if ($null -eq $entry.Value -or [string]::IsNullOrWhiteSpace([string]$entry.Value)) {
                    Remove-Item -Path "Env:$($entry.Key)" -ErrorAction SilentlyContinue
                }
                else {
                    Set-Item -Path "Env:$($entry.Key)" -Value ([string]$entry.Value)
                }
            }
        }

        & aws @Arguments
        if ($LASTEXITCODE -ne 0) {
            throw "AWS CLI command failed: aws $($Arguments -join ' ')"
        }
    }
    finally {
        foreach ($entry in $previousValues.GetEnumerator()) {
            if ($null -eq $entry.Value) {
                Remove-Item -Path "Env:$($entry.Key)" -ErrorAction SilentlyContinue
            }
            else {
                Set-Item -Path "Env:$($entry.Key)" -Value ([string]$entry.Value)
            }
        }
    }
}
