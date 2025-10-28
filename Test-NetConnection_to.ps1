# Define the target server and port
$server = "phcgafstorage.file.core.windows.net"
$port = 445

# Define the output CSV file
$outputFile = "ConnectionTestResults.csv"

# Initialize the CSV file with headers
"Timestamp,Status,Latency" | Out-File -FilePath $outputFile -Encoding utf8

# Function to test connection and log results
function Test-ConnectionIndefinitely {
    while ($true) {
        $result = Test-NetConnection -ComputerName $server -Port $port
        $timestamp = Get-Date -Format "yyyy-MM-dd HH:mm:ss"
        $status = if ($result.TcpTestSucceeded) { "Success" } else { "Failed" }
        $latency = $result.PingMsec

        # Log the result to the CSV file
        "$timestamp,$status,$latency" | Out-File -FilePath $outputFile -Append -Encoding utf8dir

        # Wait for a short interval before the next test
        Start-Sleep -Seconds 5
    }
}

# Start the connection test
Test-ConnectionIndefinitely

Test-NetConnection -ComputerName $server -Port $port