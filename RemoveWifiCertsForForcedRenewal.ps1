$oldCaName = "Old_CA_Name"  # Replace with the decommissioned CA's name
#Get-ChildItem -Path Cert:\LocalMachine\My | Where-Object { $_.Issuer -like "*$oldCaName*" } | Remove-Item
Get-ChildItem -Path Cert:\LocalMachine\My | Where-Object { $_.Issuer -like "*$oldCaName*" }