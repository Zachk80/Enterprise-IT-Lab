#Requires -RunAsAdministrator
#Requires -Modules ActiveDirectory

param(
    [string]$ExportPath
)

$ErrorActionPreference = "Stop"

$Checks = [ordered]@{
    "Password length >= 14" = {
        (Get-ADDefaultDomainPasswordPolicy).MinPasswordLength -ge 14
    }
    "Password complexity" = {
        (Get-ADDefaultDomainPasswordPolicy).ComplexityEnabled
    }
    "Password history >= 24" = {
        (Get-ADDefaultDomainPasswordPolicy).PasswordHistoryCount -ge 24
    }
    "Lockout threshold 1-3" = {
        (Get-ADDefaultDomainPasswordPolicy).LockoutThreshold -in 1..3
    }
    "Reversible encryption disabled" = {
        -not (Get-ADDefaultDomainPasswordPolicy).ReversibleEncryptionEnabled
    }
    "All firewalls enabled" = {
        @(Get-NetFirewallProfile -PolicyStore ActiveStore |
            Where-Object Enabled -ne $true).Count -eq 0
    }
    "Firewall inbound blocked" = {
        @(Get-NetFirewallProfile -PolicyStore ActiveStore |
            Where-Object DefaultInboundAction -ne "Block").Count -eq 0
    }
    "Firewall logging enabled" = {
        @(Get-NetFirewallProfile -PolicyStore ActiveStore |
            Where-Object {
                $_.LogBlocked -ne "True" -or $_.LogAllowed -ne "True"
            }).Count -eq 0
    }
    "Defender antivirus enabled" = {
        (Get-MpComputerStatus).AntivirusEnabled
    }
    "Real-time protection" = {
        (Get-MpComputerStatus).RealTimeProtectionEnabled
    }
    "Behavior monitoring" = {
        (Get-MpComputerStatus).BehaviorMonitorEnabled
    }
    "PUA protection enabled" = {
        (Get-MpPreference).PUAProtection -eq 1
    }
    "Signatures <= 7 days old" = {
        (Get-MpComputerStatus).AntivirusSignatureAge -le 7
    }
    "SMBv1 disabled" = {
        -not (Get-SmbServerConfiguration).EnableSMB1Protocol
    }
    "SMB signing required" = {
        (Get-SmbServerConfiguration).RequireSecuritySignature
    }
    "Enterprise Admins empty" = {
        @(Get-ADGroupMember "Enterprise Admins").Count -eq 0
    }
    "Schema Admins empty" = {
        @(Get-ADGroupMember "Schema Admins").Count -eq 0
    }
    "Security log >= 1024 MB" = {
        (Get-WinEvent -ListLog Security).MaximumSizeInBytes -ge 1024MB
    }
    "System log >= 64 MB" = {
        (Get-WinEvent -ListLog System).MaximumSizeInBytes -ge 64MB
    }
    "Application log >= 64 MB" = {
        (Get-WinEvent -ListLog Application).MaximumSizeInBytes -ge 64MB
    }
}

$Results = foreach ($Check in $Checks.GetEnumerator()) {
    $Detail = ""

    try {
        $Passed = & $Check.Value
        $Status = if ($Passed -eq $true) {
            "PASS"
        } else {
            "FINDING"
        }
    }
    catch {
        $Status = "ERROR"
        $Detail = $_.Exception.Message
    }

    [PSCustomObject]@{
        Control = $Check.Key
        Result  = $Status
        Detail  = $Detail
    }
}

Clear-Host
Write-Host "SERVER SECURITY ASSESSMENT" -ForegroundColor Cyan
Write-Host "Computer: $env:COMPUTERNAME"

$Results |
Select-Object Control,Result |
Format-Table -AutoSize

Write-Host "Passed: $(@($Results | Where-Object Result -eq 'PASS').Count)"
Write-Host "Findings: $(@($Results | Where-Object Result -eq 'FINDING').Count)"
Write-Host "Errors: $(@($Results | Where-Object Result -eq 'ERROR').Count)"
Write-Host "Total controls: $($Results.Count)"

if ($ExportPath) {
    $Results | Export-Csv -Path $ExportPath `
        -NoTypeInformation -Encoding UTF8

    Write-Host "Report exported: $ExportPath"
}
