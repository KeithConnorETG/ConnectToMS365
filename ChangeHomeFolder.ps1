# Set-ADUserHomeFolder.ps1
# Description: Updates the home folder attribute for AD users based on the first letter of their username.
# Users with usernames starting A-M get \\FILE-06c.csf.local\user_shares\%username%.
# Users with usernames starting N-Z get \\FILE-06d.csf.local\user_shares\%username%.
# Home drive is set to P: for all users.

# Import the Active Directory module
Import-Module ActiveDirectory -ErrorAction Stop

# Define log file path
$logFile = "C:\Logs\Set-ADUserHomeFolder_$(Get-Date -Format 'yyyyMMdd_HHmmss').log"

# Function to write to log file
function Write-Log {
    param($Message)
    $logMessage = "$(Get-Date -Format 'yyyy-MM-dd HH:mm:ss'): $Message"
    Write-Output $logMessage | Out-File -FilePath $logFile -Append
}

# Create log directory if it doesn't exist
$logDir = Split-Path $logFile -Parent
if (-not (Test-Path $logDir)) {
    New-Item -ItemType Directory -Path $logDir -Force
}

Write-Log "Starting script to update AD user home folders."

try {
    # Get all enabled AD users
    $users = Get-ADUser -Filter {Enabled -eq $true} -Properties SamAccountName, HomeDirectory, HomeDrive -ErrorAction Stop
    Write-Log "Retrieved $($users.Count) enabled users from Active Directory."

    foreach ($user in $users) {
        $username = $user.SamAccountName
        $firstLetter = $username.Substring(0,1).ToUpper()

        # Determine home folder based on first letter
        if ($firstLetter -ge 'A' -and $firstLetter -le 'M') {
            $homeFolder = "\\FILE-06c.csf.local\user_shares\$username"
        }
        elseif ($firstLetter -ge 'N' -and $firstLetter -le 'Z') {
            $homeFolder = "\\FILE-06d.csf.local\user_shares\$username"
        }
        else {
            Write-Log "Skipping user $username - invalid first character."
            continue
        }

        try {
            # Check if home folder or home drive needs updating
            if ($user.HomeDirectory -ne $homeFolder -or $user.HomeDrive -ne 'P:') {
                # Update the home folder and home drive
                Set-ADUser -Identity $user -HomeDirectory $homeFolder -HomeDrive "P:" -ErrorAction Stop
                Write-Log "Updated home folder for $username to $homeFolder with home drive P:"
            }
            else {
                Write-Log "No update needed for $username - home folder and drive already set to $homeFolder and P:"
            }
        }
        catch {
            Write-Log "Error updating home folder for $username : $_"
        }
    }

    Write-Log "Script completed successfully."
}
catch {
    Write-Log "Error running script: $_"
    Write-Error "Script failed: $_"
}