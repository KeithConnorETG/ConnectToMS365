# Define the target IP address and output CSV file
$target = "8.8.8.8"
$outputFile = "ping_results.csv"

# Initialize the CSV file with headers
"Date,Time,RoundTripTime,Status" | Out-File -FilePath $outputFile

# Function to calculate jitter
function Calculate-Jitter {
    param (
        [int[]]$pingTimes
    )
    $jitter = 0
    if ($pingTimes.Count -gt 1) {
        for ($i = 1; $i -lt $pingTimes.Count; $i++) {
            $jitter += [math]::Abs($pingTimes[$i] - $pingTimes[$i - 1])
        }
        $jitter /= ($pingTimes.Count - 1)
    }
    return $jitter
}

# Initialize an array to store ping times
$pingTimes = @()

# Continuously ping the target and record results
while ($true) {
    $ping = Test-Connection -ComputerName $target -Count 1 -ErrorAction SilentlyContinue
    $date = Get-Date -Format "yyyy-MM-dd"
    $time = Get-Date -Format "HH:mm:ss"
    if ($ping) {
        $roundTripTime = $ping.ResponseTime
        $status = "Success"
        if ($roundTripTime -gt 10) {
            $roundTripTime = "$roundTripTime (High)"
        }
        $pingTimes += $roundTripTime
    } else {
        $roundTripTime = "N/A"
        $status = "Failed"
    }
    "$date,$time,$roundTripTime,$status" | Out-File -FilePath $outputFile -Append
    Start-Sleep -Seconds 1
}

# Calculate and append jitter to the CSV file when the script is stopped
$jitter = Calculate-Jitter -pingTimes $pingTimes
"Jitter,$jitter" | Out-File -FilePath $outputFile -Append