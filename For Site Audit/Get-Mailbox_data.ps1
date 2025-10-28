Connect-ExchangeOnline

Get-Mailbox -RecipientTypeDetails UserMailbox -ResultSize Unlimited |
Select-Object DisplayName,
              UserPrincipalName,
              RecipientTypeDetails,
              PrimarySmtpAddress,
              Alias,
              ArchiveDatabase |
ForEach-Object {
    $stats = Get-MailboxStatistics $_.UserPrincipalName

    # Extract bytes from TotalItemSize string (e.g., "72,578,066,677 bytes")
    $sizeString = $stats.TotalItemSize.ToString()
    $bytesMatch = [regex]::Match($sizeString, '(\\d[\\d,]*) bytes')
    $bytes = if ($bytesMatch.Success) { $bytesMatch.Groups[1].Value.Replace(',', '') } else { 0 }

    [PSCustomObject]@{
        DisplayName         = $_.DisplayName
        UserPrincipalName   = $_.UserPrincipalName
        MailboxType         = $_.RecipientTypeDetails
        PrimarySmtpAddress  = $_.PrimarySmtpAddress
        Alias               = $_.Alias
        ItemCount           = $stats.ItemCount
        TotalSize           = $sizeString
        'Total Size (Bytes)'= $bytes
        ArchiveStatus       = if ($_.ArchiveDatabase) { "Enabled" } else { "Disabled" }
    }
} | Export-Csv -Path "C:\\temp\\MailboxDetails.csv" -NoTypeInformation