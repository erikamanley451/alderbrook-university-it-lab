# Monitor additions to the Staff global security group.
# Run on AU-DC01 with permission to read its Security log.
# Checks the last 24 hours and skips events already in the CSV.

$ErrorActionPreference = "Stop"
Import-Module ActiveDirectory

$reportFolder = "C:\Reports\StaffGroupAlerts"
$reportFile = Join-Path $reportFolder "StaffGroupAlerts.csv"

New-Item -Path $reportFolder -ItemType Directory -Force |
    Out-Null

# Match the group's SID rather than relying only on its name.
$staffGroupSid = (Get-ADGroup -Identity "Staff").SID.Value

# Remember events already recorded.
$recordedIds = @{}

if (Test-Path $reportFile) {
    foreach ($row in (Import-Csv -Path $reportFile)) {
        $recordedIds[[string]$row.RecordId] = $true
    }
}

# Read only recent global-group addition events.
$events = @()

try {
    $events = @(
        Get-WinEvent -FilterHashtable @{
            LogName   = "Security"
            Id        = 4728
            StartTime = (Get-Date).AddHours(-24)
        } -ErrorAction Stop
    )
}
catch {
    
    if ($_.FullyQualifiedErrorId -notlike "NoMatchingEventsFound*") {
        throw
    }
}

$newAlerts = 0

foreach ($event in ($events | Sort-Object RecordId)) {
    $recordId = [string]$event.RecordId

    if ($recordedIds.ContainsKey($recordId)) {
        continue
    }

    # Read named XML fields rather than parsing the message text.
    [xml]$eventXml = $event.ToXml()
    $fields = @{}

    foreach ($item in $eventXml.Event.EventData.Data) {
        $fields[$item.GetAttribute("Name")] = $item.InnerText
    }

    if ($fields["TargetSid"] -ne $staffGroupSid) {
        continue
    }

    $administrator = "{0}\{1}" -f `
        $fields["SubjectDomainName"], `
        $fields["SubjectUserName"]

    $alert = [PSCustomObject]@{
        TimeCreated  = $event.TimeCreated.ToString("o")
        Computer     = $event.MachineName
        EventId      = $event.Id
        RecordId     = $event.RecordId
        Action       = "Member added to Staff"
        ChangedBy    = $administrator
        AddedMember  = $fields["MemberName"]
        AddedUserSid = $fields["MemberSid"]
        Group        = $fields["TargetUserName"]
        ReviewStatus = "Needs review"
    }

    $alert | Export-Csv -Path $reportFile `
        -Append -NoTypeInformation -Encoding UTF8

    $recordedIds[$recordId] = $true
    $newAlerts++

    Write-Warning (
        "STAFF GROUP CHANGE: {0} added {1} at {2}" -f `
        $administrator, `
        $fields["MemberName"], `
        $event.TimeCreated
    )
}

Write-Output "New alerts recorded: $newAlerts"
Write-Output "Alert report: $reportFile"
