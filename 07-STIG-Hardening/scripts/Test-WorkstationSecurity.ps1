#Requires -RunAsAdministrator

param(
    [string]$ExportPath
)

$ErrorActionPreference = "Stop"

$Checks = [ordered]@{
    "Domain secure channel" = {
        Test-ComputerSecureChannel
    }
    "All firewalls enabled" = {
        @(Get-NetFirewallProfile -PolicyStore ActiveStore |
            Where-Object Enabled -ne $true).Count -eq 0
    }
    "Firewall inbound blocked" = {
        @(Get-NetFirewallProfile -PolicyStore ActiveStore |
            Where-Object DefaultInboundAction -ne "Block").Count -eq 0
    }
    "Defender antivirus" = {
        (Get-MpComputerStatus).AntivirusEnabled
    }
    "Real-time protection" = {
        (Get-MpComputerStatus).RealTimeProtectionEnabled
    }
    "Behavior monitoring" = {
        (Get-MpComputerStatus).BehaviorMonitorEnabled
    }
    "Download scanning" = {
        (Get-MpComputerStatus).IoavProtectionEnabled
    }
    "Script scanning" = {
        (Get-MpPreference).DisableScriptScanning -eq $false
    }
    "Archive scanning" = {
        (Get-MpPreference).DisableArchiveScanning -eq $false
    }
    "PUA protection" = {
        (Get-MpPreference).PUAProtection -eq 1
    }
    "Signatures <= 7 days old" = {
        (Get-MpComputerStatus).AntivirusSignatureAge -le 7
    }
    "SMB client signing required" = {
        (Get-SmbClientConfiguration).RequireSecuritySignature
    }
    "Inactivity lock 1-900 sec" = {
        $Value = Get-ItemPropertyValue `
            -Path "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\System" `
            -Name InactivityTimeoutSecs `
            -ErrorAction SilentlyContinue

        $Value -gt 0 -and $Value -le 900
    }
    "Security log >= 1024 MB" = {
        (Get-WinEvent -ListLog Security).MaximumSizeInBytes -ge 1024MB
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
Write-Host "WORKSTATION SECURITY ASSESSMENT" -ForegroundColor Cyan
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
