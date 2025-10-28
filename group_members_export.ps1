# Import the Active Directory module
Import-Module ActiveDirectory

# Define the group name and output CSV file
$groupName = "YourGroupName"
$outputFile = "GroupMembers.csv"

# Get the group members
$groupMembers = Get-ADGroupMember -Identity $groupName

# Select the properties you want to export
$groupMembers | Select-Object Name, SamAccountName, UserPrincipalName | Export-Csv -Path $outputFile -NoTypeInformation

Write-Output "Group members have been exported to $outputFile"