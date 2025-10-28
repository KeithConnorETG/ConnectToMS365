# Configuration
$vCenterServer = "10.2.115.120"  # Replace with your vCenter server FQDN or IP
$vCenterUsername = "administrator@vsphere.local"  # Replace with your vCenter username
$vCenterPassword = "Password"  # Replace with your vCenter password
$TagCategoryName = "Replication"  # Category for the tag
$TagName = "Veeam_Ignore_Reporting_Backup"  # Tag to assign
$CsvPath = "C:\Users\KeithConnor\OneDrive - EVERYTHING TECH LIMITED\Tickets\CSF\59712 Rep Bckup ignore list\VMsToTag.csv"  # Path to CSV with VM names (column header: Name)

# Configure PowerCLI to ignore invalid SSL certificates
Set-PowerCLIConfiguration -InvalidCertificateAction Ignore -Confirm:$false

# Connect to vCenter
try {
    Connect-VIServer -Server $vCenterServer -User $vCenterUsername -Password $vCenterPassword -ErrorAction Stop
} catch {
    Write-Host "Failed to connect to vCenter: $_" -ForegroundColor Red
    exit
}

# Get the existing tag and category
try {
    $tag = Get-Tag -Name $TagName -Category $TagCategoryName -ErrorAction Stop
    $category = Get-TagCategory -Name $TagCategoryName -ErrorAction Stop
} catch {
    Write-Host "Tag ${TagName} or category ${TagCategoryName} not found: $_" -ForegroundColor Red
    Disconnect-VIServer -Server $vCenterServer -Confirm:$false
    exit
}

# Check category cardinality
if ($category.Cardinality -eq "Single") {
    Write-Host "Warning: Category ${TagCategoryName} has Single cardinality. Only one tag per VM is allowed." -ForegroundColor Yellow
}

# Import VMs from CSV
try {
    $vms = Import-Csv -Path $CsvPath
} catch {
    Write-Host "Failed to read CSV file: $_" -ForegroundColor Red
    Disconnect-VIServer -Server $vCenterServer -Confirm:$false
    exit
}

# Assign the tag to each VM
foreach ($vm in $vms) {
    $vmName = $vm.Name
    $vmObject = Get-VM -Name $vmName -ErrorAction SilentlyContinue
    if ($vmObject) {
        # Check if the VM already has the target tag
        $existingTags = Get-TagAssignment -Entity $vmObject -Category $TagCategoryName -ErrorAction SilentlyContinue
        $hasTargetTag = $existingTags | Where-Object { $_.Tag.Name -eq $TagName }

        if ($hasTargetTag) {
            Write-Host "VM ${vmName} already has tag ${TagName}" -ForegroundColor Yellow
            continue
        }

        # Check for other tags in the same category
        if ($existingTags -and $category.Cardinality -eq "Single") {
            Write-Host "VM ${vmName} has another tag in category ${TagCategoryName}: $($existingTags.Tag.Name). Cannot assign ${TagName} due to Single cardinality." -ForegroundColor Red
            continue
        }

        # Assign the tag
        try {
            Write-Host "Assigning tag ${TagName} to VM ${vmName}"
            New-TagAssignment -Tag $tag -Entity $vmObject -ErrorAction Stop
        } catch {
            Write-Host "Failed to assign tag to VM ${vmName}: $_" -ForegroundColor Red
        }
    } else {
        Write-Host "VM ${vmName} not found in vCenter" -ForegroundColor Red
    }
}

# Disconnect from vCenter
Disconnect-VIServer -Server $vCenterServer -Confirm:$false