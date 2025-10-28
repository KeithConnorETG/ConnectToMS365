# PowerShell Menu Script thanks - Connect to Exchange Online, Microsoft Teams, Entra (Microsoft Graph), or Quit
#Install the following Mods
#    "Install-Module Microsoft.Graph -Scope CurrentUser" first. for Entra use
#    Install-Module Microsoft.Graph -Scope CurrentUser -Repository PSGallery -Force
#    Install-Module Microsoft.Graph -Force

# Ensure required modules are available
if (-not (Get-Module -ListAvailable -Name ExchangeOnlineManagement)) {
    Write-Host "⚠️ ExchangeOnlineManagement module not found. Please install it using 'Install-Module -Name ExchangeOnlineManagement'." -ForegroundColor Red
    exit
}
if (-not (Get-Module -ListAvailable -Name MicrosoftTeams)) {
    Write-Host "⚠️ MicrosoftTeams module not found. Please install it using 'Install-Module -Name MicrosoftTeams'." -ForegroundColor Red
    exit
}
$teamsModule = Get-Module -ListAvailable -Name MicrosoftTeams | Sort-Object Version -Descending | Select-Object -First 1
if ($teamsModule.Version -lt [Version]"6.0.0") {
    Write-Host "⚠️ MicrosoftTeams module version $($teamsModule.Version) is outdated. Please update to version 6.0.0 or higher using 'Update-Module -Name MicrosoftTeams'." -ForegroundColor Red
    exit
}
if (-not (Get-Module -ListAvailable -Name Microsoft.Graph)) {
    Write-Host "⚠️ Microsoft.Graph module not found. Please install it using 'Install-Module Microsoft.Graph -Scope CurrentUser'." -ForegroundColor Red
    exit
}

Import-Module ExchangeOnlineManagement -ErrorAction SilentlyContinue
Import-Module MicrosoftTeams -ErrorAction SilentlyContinue
Import-Module Microsoft.Graph -ErrorAction SilentlyContinue

function Show-Menu {
    Clear-Host
    Write-Host "=== PowerShell Menu ===" -ForegroundColor Cyan
    Write-Host "1. Connect to Exchange Online"
    Write-Host "2. Connect to Microsoft Teams"
    Write-Host "3. Connect to Entra (Microsoft Graph)"
    Write-Host "Q. Quit"
}

function Connect-Exchange {
    $upn = Read-Host "Enter your User Principal Name (e.g., user@domain.com)"
    try {
        Connect-ExchangeOnline -UserPrincipalName $upn -ErrorAction Stop
        Write-Host "✅ Connected to Exchange Online as $upn" -ForegroundColor Green
        Write-Host "To return to the menu, type 'Disconnect-ExchangeOnline' and press Enter." -ForegroundColor Green
    } catch {
        Write-Host "`n❌ Failed to connect: $($_.Exception.Message)" -ForegroundColor Red
        [void][System.Console]::ReadLine()
        Start-Menu
    }
}

function Connect-Teams {
    try {
        $teamsEndpoint = Test-NetConnection -ComputerName "api.teams.microsoft.com" -Port 443 -ErrorAction SilentlyContinue
        if (-not $teamsEndpoint.TcpTestSucceeded) {
            throw "Network connectivity to Teams endpoint failed."
        }
        $teamsCachePath = "$env:APPDATA\Microsoft\Teams"
        if (Test-Path $teamsCachePath) {
            Remove-Item -Path $teamsCachePath -Recurse -Force -ErrorAction SilentlyContinue
            Write-Host "Teams cache cleared." -ForegroundColor Yellow
        }
        Connect-MicrosoftTeams -ErrorAction Stop
        Write-Host "✅ Connected to Microsoft Teams" -ForegroundColor Green
        Write-Host "To return to the menu, type 'Disconnect-MicrosoftTeams' and press Enter." -ForegroundColor Green
    } catch {
        Write-Host "`n❌ Failed to connect to Microsoft Teams: $($_.Exception.Message)" -ForegroundColor Red
        [void][System.Console]::ReadLine()
        Start-Menu
    }
}

function Connect-Entra {
    try {
        Connect-MgGraph -Scopes "User.Read.All", "Directory.Read.All" -ErrorAction Stop
        $context = Get-MgContext
        Write-Host "✅ Connected to Entra ID (Microsoft Graph) as $($context.Account)" -ForegroundColor Green
        Write-Host "To return to the menu, type 'Disconnect-MgGraph' and press Enter." -ForegroundColor Green
    } catch {
        Write-Host "`n❌ Failed to connect to Entra: $($_.Exception.Message)" -ForegroundColor Red
        [void][System.Console]::ReadLine()
        Start-Menu
    }
}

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

function Disconnect-MgGraph {
    Disconnect-MgGraph -ErrorAction SilentlyContinue
    Write-Host "`nDisconnected from Microsoft Graph." -ForegroundColor Yellow
    Start-Menu
}

function Start-Menu {
    Show-Menu
    $choice = Read-Host "Enter your choice"

    switch ($choice.ToUpper()) {
        '1' { Connect-Exchange }
        '2' { Connect-Teams }
        '3' { Connect-Entra }
        'Q' {
            Write-Host "`n👋 Exiting script. Goodbye!"
            Disconnect-ExchangeOnline -ErrorAction SilentlyContinue
            Disconnect-MicrosoftTeams -ErrorAction SilentlyContinue
            Disconnect-MgGraph -ErrorAction SilentlyContinue
            exit
        }
        default {
            Write-Host "`n⚠️ Invalid selection. Please try again."
            [void][System.Console]::ReadLine()
            Start-Menu
        }
    }
}

Start-Menu
