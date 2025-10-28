<#
.SYNOPSIS
    Scans a range of IP addresses for known open ports and outputs the results in a table.

.DESCRIPTION
    This script takes a base IP address (e.g., "192.168.1.") and a start and end
    value for the last octet of the IP range. It then iterates through each IP
    in the specified range and attempts to connect to a predefined list of common
    ports. Open ports are reported in a formatted table.

.PARAMETER BaseIP
    The base part of the IP address (e.g., "192.168.1."). The script will append
    the last octet to this base.

.PARAMETER StartOctet
    The starting value for the last octet of the IP address range (e.g., 1).

.PARAMETER EndOctet
    The ending value for the last octet of the IP address range (e.g., 254).

.PARAMETER PortsToScan
    An array of integer port numbers to scan. Defaults to a list of common ports
    if not specified.

.EXAMPLE
    .\Scan-IPRangePorts.ps1 -BaseIP "192.168.1." -StartOctet 1 -EndOctet 254

    This command scans IP addresses from 192.168.1.1 to 192.168.1.254 for open ports.

.EXAMPLE
    .\Scan-IPRangePorts.ps1 -BaseIP "10.0.0." -StartOctet 10 -EndOctet 20 -PortsToScan 80,443,22

    This command scans IP addresses from 10.0.0.10 to 10.0.0.20 for ports 80, 443, and 22.
#>

param(
    [Parameter(Mandatory=$true)]
    [string]$BaseIP,

    [Parameter(Mandatory=$true)]
    [int]$StartOctet,

    [Parameter(Mandatory=$true)]
    [int]$EndOctet,

    [int[]]$PortsToScan = @(
        21,    # FTP
        22,    # SSH
        23,    # Telnet
        25,    # SMTP
        53,    # DNS
        80,    # HTTP
        110,   # POP3
        135,   # RPC
        139,   # NetBIOS Session Service
        3389,  # RDP (Remote Desktop Protocol)
        443,   # HTTPS
        445,   # SMB (Server Message Block)
        5900   # VNC
    )
)

# Validate octet range
if ($StartOctet -gt $EndOctet) {
    Write-Error "StartOctet cannot be greater than EndOctet."
    exit 1
}
if ($StartOctet -lt 1 -or $EndOctet -gt 254) {
    Write-Warning "IP octets typically range from 1 to 254. Adjusting to valid range if outside."
    $StartOctet = [System.Math]::Max(1, $StartOctet)
    $EndOctet = [System.Math]::Min(254, $EndOctet)
}

Write-Host "Starting port scan for IP range: $($BaseIP)$($StartOctet) - $($BaseIP)$($EndOctet)"
Write-Host "Scanning ports: $($PortsToScan -join ', ')"
Write-Host ""

# Array to store results
$scanResults = @()

# Iterate through the IP address range
for ($i = $StartOctet; $i -le $EndOctet; $i++) {
    $currentIP = "$($BaseIP)$($i)"
    Write-Host "Scanning $($currentIP)..." -NoNewline

    $openPortsForHost = @()

    # Iterate through the ports to scan
    foreach ($port in $PortsToScan) {
        try {
            # Test-NetConnection is used to check port connectivity.
            # -InformationLevel Quiet suppresses verbose output, making it faster.
            # -ErrorAction SilentlyContinue prevents errors from stopping the script.
            # -WarningAction SilentlyContinue suppresses warnings for unreachable hosts.
            $connectionResult = Test-NetConnection -ComputerName $currentIP -Port $port -InformationLevel Quiet -ErrorAction SilentlyContinue -WarningAction SilentlyContinue -OutVariable tncResult -TimeoutSeconds 1

            # Check if the connection was successful (port is open)
            if ($connectionResult.TcpTestSucceeded) {
                $openPortsForHost += $port
            }
        }
        catch {
            # Catch specific errors if Test-NetConnection fails for other reasons (e.g., DNS resolution issues)
            Write-Warning "Error scanning $($currentIP) on port $($port): $($_.Exception.Message)"
        }
    }

    # Add results for the current IP to the overall results array
    if ($openPortsForHost.Count -gt 0) {
        $scanResults += [PSCustomObject]@{
            'IP Address' = $currentIP
            'Open Ports' = ($openPortsForHost -join ', ')
        }
        Write-Host " Found open ports: $($openPortsForHost -join ', ')"
    } else {
        $scanResults += [PSCustomObject]@{
            'IP Address' = $currentIP
            'Open Ports' = 'None found'
        }
        Write-Host " No open ports found."
    }
}

Write-Host ""
Write-Host "Scan Complete. Results:"
Write-Host "-----------------------"

# Display the results in a formatted table
if ($scanResults.Count -gt 0) {
    $scanResults | Format-Table -AutoSize
} else {
    Write-Host "No hosts with open ports were found in the specified range."
}
