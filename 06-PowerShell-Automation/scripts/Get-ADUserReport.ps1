
# Active Directory User Reporting
# Domain: corp.lab

Import-Module ActiveDirectory -ErrorAction Stop

$ErrorActionPreference = "Stop"

# Configure timestamped report directory
$Timestamp = Get-Date -Format "yyyy-MM-dd_HH-mm-ss"
$ReportPath = Join-Path "C:\Scripts\Reports" $Timestamp

try {
    New-Item -Path $ReportPath -ItemType Directory `
        -Force | Out-Null

    # Retrieve required AD attributes in one query
    $Properties = @(
        "Enabled"
        "Department"
        "LastLogonDate"
        "PasswordLastSet"
        "PasswordNeverExpires"
        "PasswordExpired"
        "PasswordNotRequired"
        "LockedOut"
        "pwdLastSet"
        "msDS-UserPasswordExpiryTimeComputed"
    )

    $Users = @(Get-ADUser -Filter * -Properties $Properties)

    # Categorize accounts
    $EnabledUsers = @($Users | Where-Object Enabled -eq $true)
    $DisabledUsers = @($Users | Where-Object Enabled -eq $false)

    # Export enabled accounts
    $EnabledUsers |
        Select-Object Name,SamAccountName,Department,LastLogonDate |
        Export-Csv -Path "$ReportPath\Enabled-Users.csv" `
            -NoTypeInformation -Encoding UTF8

    # Export disabled accounts
    $DisabledUsers |
        Select-Object Name,SamAccountName,Department,LastLogonDate |
        Export-Csv -Path "$ReportPath\Disabled-Users.csv" `
            -NoTypeInformation -Encoding UTF8

    # Generate departmental security group report
    $Groups = @(
        "GG_IT_Users"
        "GG_Finance_Users"
        "GG_HR_Users"
    )

    $GroupReport = @(foreach ($Group in $Groups) {
        Get-ADGroupMember -Identity $Group |
            Where-Object ObjectClass -eq "user" |
            Select-Object @{Name="Group";Expression={$Group}},
                Name,SamAccountName
    })

    $GroupReport |
        Export-Csv -Path "$ReportPath\Group-Memberships.csv" `
            -NoTypeInformation -Encoding UTF8

    # Generate password expiration report
    $Users |
        Select-Object Name,SamAccountName,Enabled,
            PasswordLastSet,PasswordNeverExpires,
            @{Name="PasswordExpires";Expression={
                $Value = $_."msDS-UserPasswordExpiryTimeComputed"

                if ($null -eq $Value -or
                    $Value -le 0 -or
                    $Value -eq [long]::MaxValue) {
                    $null
                }
                else {
                    [datetime]::FromFileTime($Value)
                }
            }} |
        Export-Csv -Path "$ReportPath\Password-Expiration.csv" `
            -NoTypeInformation -Encoding UTF8

    # Generate detailed password status report
    $Users |
        Select-Object Name,SamAccountName,Enabled,
            PasswordLastSet,PasswordNeverExpires,
            PasswordExpired,PasswordNotRequired,LockedOut,
            @{Name="PasswordChangeRequired";Expression={
                $_.pwdLastSet -eq 0
            }} |
        Export-Csv -Path "$ReportPath\Password-Status.csv" `
            -NoTypeInformation -Encoding UTF8

    # Generate account summary
    $Summary = [PSCustomObject]@{
        GeneratedAt = Get-Date -Format "yyyy-MM-dd HH:mm:ss"
        Domain = (Get-ADDomain).DNSRoot
        TotalAccounts = $Users.Count
        EnabledAccounts = $EnabledUsers.Count
        DisabledAccounts = $DisabledUsers.Count
        LockedAccounts = @(
            $Users | Where-Object LockedOut -eq $true
        ).Count
        ExpiredPasswords = @(
            $Users | Where-Object PasswordExpired -eq $true
        ).Count
        NonExpiringPasswords = @(
            $Users | Where-Object PasswordNeverExpires -eq $true
        ).Count
        PasswordNotRequired = @(
            $Users | Where-Object PasswordNotRequired -eq $true
        ).Count
        DepartmentGroupMemberships = $GroupReport.Count
    }

    $Summary |
        Export-Csv -Path "$ReportPath\Account-Summary.csv" `
            -NoTypeInformation -Encoding UTF8

    # Display results
    Write-Host "`nREPORT GENERATION SUCCESSFUL" -ForegroundColor Green

    $Summary | Format-List

    Write-Host "Generated reports:" -ForegroundColor Cyan

    Get-ChildItem -Path $ReportPath -Filter "*.csv" |
        Select-Object Name,Length |
        Format-Table -AutoSize

    Write-Host "Report location: $ReportPath"
}
catch {
    Write-Host "REPORT GENERATION FAILED" -ForegroundColor Red
    Write-Host $_.Exception.Message
    Write-Warning "Reports may be incomplete."
    throw
}
