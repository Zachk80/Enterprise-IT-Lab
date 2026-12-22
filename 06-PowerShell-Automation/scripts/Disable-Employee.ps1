
# Active Directory Employee Offboarding
# Domain: corp.lab

Import-Module ActiveDirectory -ErrorAction Stop

# Configure logging
$LogDirectory = "C:\Scripts\Logs"
$LogFile = Join-Path $LogDirectory "Offboarding.log"
$DisabledOU = "OU=Disabled Users,DC=corp,DC=lab"

New-Item -Path $LogDirectory -ItemType Directory `
    -Force -ErrorAction Stop | Out-Null

function Write-Log {
    param([string]$Message)

    $Timestamp = Get-Date -Format "yyyy-MM-dd HH:mm:ss"
    $Entry = "$Timestamp | $env:USERDOMAIN\$env:USERNAME | $Message"

    Add-Content -Path $LogFile -Value $Entry -ErrorAction Stop
    Write-Host $Entry
}

# Collect username
$Username = (Read-Host "Enter username to offboard").Trim()

if (-not $Username) {
    Write-Host "Username is required." -ForegroundColor Red
    return
}

try {
    # Retrieve account and verify destination
    $User = Get-ADUser -Identity $Username `
        -Properties MemberOf,AdminCount,PrimaryGroupID `
        -ErrorAction Stop

    Get-ADOrganizationalUnit -Identity $DisabledOU `
        -ErrorAction Stop | Out-Null

    # Protect sensitive accounts
    if (
        $User.SID.Value -match '-(500|501|502)$' -or
        $User.AdminCount -eq 1 -or
        $User.PrimaryGroupID -ne 513 -or
        $User.SamAccountName -eq $env:USERNAME
    ) {
        Write-Log "BLOCKED: Protected account $Username"
        return
    }

    # Check direct and nested security group privileges
    $UserGroups = Get-ADAccountAuthorizationGroup `
        -Identity $User -ErrorAction Stop

    foreach ($Group in $UserGroups) {
        $SID = $Group.SID.Value

        if (
            $SID -match '^S-1-5-21-(\d+-){3}(512|516|518|519|521|526|527)$' -or
            $SID -match '^S-1-5-32-(544|548|549|550|551)$'
        ) {
            Write-Log "BLOCKED: $Username belongs to $($Group.Name)"
            return
        }
    }

    # Display account information
    Write-Host "`nEmployee: $($User.Name)"
    Write-Host "Username: $($User.SamAccountName)"
    Write-Host "Enabled:  $($User.Enabled)"

    # Require explicit confirmation
    $Confirm = (Read-Host "Offboard this account? (Y/N)").Trim()

    if ($Confirm -ne "Y") {
        Write-Host "Operation cancelled."
        return
    }

    Write-Log "START: Offboarding $Username"

    # Disable account before removing access
    Disable-ADAccount -Identity $User -ErrorAction Stop
    Write-Log "SUCCESS: Disabled $Username"

    # Remove all direct non-primary group memberships
    foreach ($GroupDN in $User.MemberOf) {
        Remove-ADGroupMember `
            -Identity $GroupDN `
            -Members $User `
            -Confirm:$false `
            -ErrorAction Stop

        Write-Log "SUCCESS: Removed membership $GroupDN"
    }

    # Move account to Disabled Users OU
    Move-ADObject `
        -Identity $User.DistinguishedName `
        -TargetPath $DisabledOU `
        -ErrorAction Stop

    Write-Log "SUCCESS: Moved $Username to Disabled Users OU"

    # Verify final account state
    $FinalUser = Get-ADUser `
        -Identity $User.ObjectGUID `
        -Properties MemberOf,PrimaryGroupID `
        -ErrorAction Stop

    $FinalUser |
        Select-Object Name,SamAccountName,Enabled,
            DistinguishedName,PrimaryGroupID,
            @{Name="RemainingDirectGroups";Expression={
                @($_.MemberOf).Count
            }} |
        Format-List

    if (
        -not $FinalUser.Enabled -and
        @($FinalUser.MemberOf).Count -eq 0 -and
        $FinalUser.DistinguishedName.EndsWith(
            ",$DisabledOU",
            [System.StringComparison]::OrdinalIgnoreCase
        )
    ) {
        Write-Log "COMPLETE: Offboarding successful for $Username"
    }
    else {
        Write-Log "WARNING: Final verification failed for $Username"
    }
}
catch {
    Write-Host "ERROR: $($_.Exception.Message)" -ForegroundColor Red

    try {
        Write-Log "FAILED: Offboarding $Username - $($_.Exception.Message)"
    }
    catch {
        Write-Warning "Unable to write to the offboarding log."
    }

    Write-Warning "Review account status before retrying."
}
