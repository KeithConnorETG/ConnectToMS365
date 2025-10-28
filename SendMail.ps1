# Define the parameters
$smtpServer = "smtp.your-email-provider.com"
$smtpFrom = "your-email@example.com"
$smtpTo = "recipient-email@example.com"
$messageSubject = "Test Email"
$messageBody = "This is a test email sent from PowerShell script."
$smtpUsername = "your-email@example.com"
$smtpPassword = "your-email-password"

# Create the secure password
$securePassword = ConvertTo-SecureString $smtpPassword -AsPlainText -Force

# Create the credentials object
$credentials = New-Object System.Management.Automation.PSCredential($smtpUsername, $securePassword)

# Send the email
Send-MailMessage -From $smtpFrom -To $smtpTo -Subject $messageSubject -Body $messageBody -SmtpServer $smtpServer -Credential $credentials -UseSsl