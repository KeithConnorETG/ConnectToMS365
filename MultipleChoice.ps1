# PowerShell Menu Script - Connect to Exchange Online, Microsoft Teams, or Quit

# Ensure required modules are available
if (-not (Get-Module -ListAvailable -Name ExchangeOnlineManagement)) {
    Write-Host "⚠️ ExchangeOnlineManagement module not found. Please install it using 'Install-Module -Name ExchangeOnlineManagement'." -ForegroundColor Red
    exit
}
if (-not (Get-Module -ListAvailable -Name MicrosoftTeams)) {
    Write-Host "⚠️ MicrosoftTeams module not found. Please install it using 'Install-Module -Name MicrosoftTeams'." -ForegroundColor Red
    exit
}
# Check MicrosoftTeams module version
$teamsModule = Get-Module -ListAvailable -Name MicrosoftTeams | Sort-Object Version -Descending | Select-Object -First 1
if ($teamsModule.Version -lt [Version]"6.0.0") {
    Write-Host "⚠️ MicrosoftTeams module version $($teamsModule.Version) is outdated. Please update to version 6.0.0 or higher using 'Update-Module -Name MicrosoftTeams'." -ForegroundColor Red
    exit
}
Import-Module ExchangeOnlineManagement -ErrorAction SilentlyContinue
Import-Module MicrosoftTeams -ErrorAction SilentlyContinue

function Show-Menu {
    Clear-Host
    Write-Host "=== PowerShell Menu ===" -ForegroundColor Cyan
    Write-Host "1. Connect to Exchange Online"
    Write-Host "2. Connect to Microsoft Teams"
    Write-Host "Q. Quit"
}

function Connect-Exchange {
    $upn = Read-Host "Enter your User Principal Name (e.g., user@domain.com)"
    try {
        Connect-ExchangeOnline -UserPrincipalName $upn -ErrorAction Stop
        Write-Host "----------------------------------------------------------------------------------------" -ForegroundColor Green
        Write-Host "✅ Connected to Exchange Online as $upn" -ForegroundColor Green
        Write-Host "✅ You are now in the Exchange Online session. Type Exchange cmdlets as needed." -ForegroundColor Green
        Write-Host ""  # Line spacer
        Write-Host "To return to the menu, type 'Disconnect-ExchangeOnline' and press Enter." -ForegroundColor Green
        Write-Host "----------------------------------------------------------------------------------------" -ForegroundColor Green
    } catch {
        Write-Host "`n❌ Failed to connect: $($_.Exception.Message)" -ForegroundColor Red
        Write-Host "`nPress Enter to return to the menu..."
        [void][System.Console]::ReadLine()
        Start-Menu
    }
}

function Connect-Teams {
    try {
        # Check network connectivity to Teams endpoints
        $teamsEndpoint = Test-NetConnection -ComputerName "api.teams.microsoft.com" -Port 443 -ErrorAction SilentlyContinue
        if (-not $teamsEndpoint.TcpTestSucceeded) {
            throw "Network connectivity to Teams endpoint (api.teams.microsoft.com:443) failed. Check your internet connection or firewall settings."
        }
        # Clear Teams cache
        Write-Host "Clearing Teams cache to prevent connection issues..." -ForegroundColor Yellow
        $teamsCachePath = "$env:APPDATA\Microsoft\Teams"
        if (Test-Path $teamsCachePath) {
            Remove-Item -Path $teamsCachePath -Recurse -Force -ErrorAction SilentlyContinue
            Write-Host "Teams cache cleared." -ForegroundColor Yellow
        }
        # Attempt to connect
        Connect-MicrosoftTeams -ErrorAction Stop
        Write-Host "----------------------------------------------------------------------------------------" -ForegroundColor Green
        Write-Host "✅ Connected to Microsoft Teams" -ForegroundColor Green
        Write-Host "✅ You are now in the Teams session. Type Teams cmdlets as needed." -ForegroundColor Green
        Write-Host ""  # Line spacer
        Write-Host "To return to the menu, type 'Disconnect-MicrosoftTeams' and press Enter." -ForegroundColor Green
        Write-Host "----------------------------------------------------------------------------------------" -ForegroundColor Green
    } catch {
        Write-Host "`n❌ Failed to connect to Microsoft Teams: $($_.Exception.Message)" -ForegroundColor Red
        Write-Host "`nTroubleshooting tips:"
        Write-Host "- Ensure your credentials are correct and you have Teams admin permissions."
        Write-Host "- Check Microsoft service status: https://status.cloud.microsoft"
        Write-Host "- Verify firewall allows Teams endpoints: https://learn.microsoft.com/en-us/microsoftteams/teams-firewall"
        Write-Host "- Try updating the MicrosoftTeams module: Update-Module -Name MicrosoftTeams"
        Write-Host "`nPress Enter to return to the menu..."
        [void][System.Console]::ReadLine()
        Start-Menu
    }
}

# Override Disconnect cmdlets to return to menu
function Disconnect-ExchangeOnline {
    Microsoft.Exchange.Management.ExoPowershellSnapin\Disconnect-ExchangeOnline -ErrorAction SilentlyContinue
    Write-Host "`nDisconnected from Exchange Online." -ForegroundColor Yellow
    Start-Menu
}

function Disconnect-MicrosoftTeams {
    Microsoft.Teams.ConfigAPI.Cmdlets\Disconnect-MicrosoftTeams -ErrorAction SilentlyContinue
    Write-Host "`nDisconnected from Microsoft Teams." -ForegroundColor Yellow
    Start-Menu
}

function Start-Menu {
    Show-Menu
    $choice = Read-Host "Enter your choice"

    switch ($choice.ToUpper()) {
        '1' { Connect-Exchange }
        '2' { Connect-Teams }
        'Q' {
            Write-Host "`n👋 Exiting script. Goodbye!"
            Disconnect-ExchangeOnline -ErrorAction SilentlyContinue
            Disconnect-MicrosoftTeams -ErrorAction SilentlyContinue
            exit
        }
        default {
            Write-Host "`n⚠️ Invalid selection. Please try again."
            Write-Host "`nPress Enter to return to the menu..."
            [void][System.Console]::ReadLine()
            Start-Menu
        }
    }
}

# Start the menu
Start-Menu