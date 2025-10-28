# Define the registry paths for Outlook add-ins
$registryPaths = @(
    "HKLM:\SOFTWARE\Microsoft\Office\Outlook\Addins",
    "HKCU:\SOFTWARE\Microsoft\Office\Outlook\Addins"
)

# Function to get ProgIDs from a registry path
function Get-OutlookAddinProgIDs {
    param (
        [string]$path
    )
    try {
        $keys = Get-ChildItem -Path $path
        foreach ($key in $keys) {
            $progID = $key.PSChildName
            Write-Output $progID
        }
    } catch {
        Write-Output "No add-ins found in $path"
    }
}

# Retrieve ProgIDs from both registry paths
foreach ($path in $registryPaths) {
    Write-Output "Checking add-ins in $path"
    Get-OutlookAddinProgIDs -path $path
}