# Export members of the university's three role groups.
# Run on AU-DC01 with the ActiveDirectory module available.

$ErrorActionPreference = "Stop"
Import-Module ActiveDirectory

$groups = @("Students", "Faculty", "Staff")
$outputFolder = "C:\Reports"

# Create the report folder if needed.
New-Item -Path $outputFolder -ItemType Directory -Force | Out-Null

# Give each report a timestamp.
$timestamp = Get-Date -Format "yyyyMMdd-HHmmss"
$outputFile = Join-Path $outputFolder "UniversityUsers-$timestamp.csv"

# Collect one row per user membership in the selected groups.
$report = @(
    foreach ($group in $groups) {
        $members = Get-ADGroupMember -Identity $group |
            Where-Object { $_.objectClass -eq "user" }

        foreach ($member in $members) {
            $user = Get-ADUser -Identity $member.DistinguishedName

            [PSCustomObject]@{
                Name     = $user.Name
                Username = $user.SamAccountName
                Group    = $group
                Enabled  = $user.Enabled
            }
        }
    }
)

# Save the report and display the results.
$report = @($report | Sort-Object Group, Name)
$report | Export-Csv -Path $outputFile -NoTypeInformation -Encoding UTF8

$report | Format-Table -AutoSize
Write-Host "Exported $($report.Count) membership rows."
Write-Host "Report saved to: $outputFile"
