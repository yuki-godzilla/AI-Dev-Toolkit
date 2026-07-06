function Get-Profiles {
    [CmdletBinding()]
    param()

    $profiles = Read-JsonConfig -RelativePath "profiles\aws.json"
    foreach ($entry in $profiles.GetEnumerator()) {
        [PSCustomObject]@{
            Alias = $entry.Key
            AWSProfile = $entry.Value.profile
            Region = $entry.Value.region
            AuthMode = if ($entry.Value.ContainsKey("authMode")) { $entry.Value.authMode } else { "direct" }
        }
    }
}
