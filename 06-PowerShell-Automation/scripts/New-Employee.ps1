
# Active Directory Employee Onboarding
# Domain: corp.lab

Import-Module ActiveDirectory -ErrorAction Stop

# Collect employee information
$FirstName = (Read-Host "Enter first name").Trim()
$LastName = (Read-Host "Enter last name").Trim()
$Username = (Read-Host "Enter username").Trim()
$Department = (Read-Host "Enter department (IT, Finance, HR)").Trim().ToUpper()

# Validate required information
if (-not $FirstName -or -not $LastName -or -not $Username) {
    Write-Host "All name and username fields are required." -ForegroundColor Red
    return
}

# Validate username format
if ($Username -notmatch '^[a-zA-Z0-9._-]{1,20}$') {
    Write-Host "Invalid username format." -ForegroundColor Red
    return
}

# Configure department assignments
switch ($Department) {
    "IT" {
        $OU = "OU=IT,OU=Departments,DC=corp,DC=lab"
        $Group = "GG_IT_Users"
        $DepartmentName = "IT"
    }
    "FINANCE" {
        $OU = "OU=Finance,OU=Departments,DC=corp,DC=lab"
        $Group = "GG_Finance_Users"
        $DepartmentName = "Finance"
    }
    "HR" {
        $OU = "OU=Human Resources,OU=Departments,DC=corp,DC=lab"
        $Group = "GG_HR_Users"
        $DepartmentName = "Human Resources"
    }
    default {
        Write-Host "Invalid department." -ForegroundColor Red
        return
    }
}

# Build account details
$FullName = "$FirstName $LastName"
$UPN = "$Username@corp.lab"
$CreatedUser = $null

try {
    # Prevent duplicate accounts
    $ExistingUser = Get-ADUser -Filter {
        SamAccountName -eq $Username -or
        UserPrincipalName -eq $UPN
    } -ErrorAction Stop

    if ($ExistingUser) {
        Write-Host "Account already exists." -ForegroundColor Yellow
        return
    }

    # Verify destination OU and security group
    Get-ADOrganizationalUnit -Identity $OU -ErrorAction Stop | Out-Null
    $TargetGroup = Get-ADGroup -Identity $Group -ErrorAction Stop

    # Securely collect initial password
    $Password = Read-Host "Enter initial password" -AsSecureString

    if ($Password.Length -eq 0) {
        Write-Host "Password cannot be empty." -ForegroundColor Red
        return
    }

    # Create account in a disabled state
    $UserParameters = @{
        Name                  = $FullName
        DisplayName           = $FullName
        GivenName             = $FirstName
        Surname               = $LastName
        SamAccountName        = $Username
        UserPrincipalName     = $UPN
        Department            = $DepartmentName
        Path                  = $OU
        Enabled               = $false
        PassThru              = $true
        ErrorAction           = "Stop"
    }

    $CreatedUser = New-ADUser @UserParameters

    # Set initial password
    Set-ADAccountPassword `
        -Identity $CreatedUser `
        -Reset `
        -NewPassword $Password `
        -ErrorAction Stop

    # Assign department security group
    Add-ADGroupMember `
        -Identity $TargetGroup `
        -Members $CreatedUser `
        -ErrorAction Stop

    # Require password change at first logon
    Set-ADUser `
        -Identity $CreatedUser `
        -ChangePasswordAtLogon $true `
        -ErrorAction Stop

    # Enable account after successful configuration
    Enable-ADAccount `
        -Identity $CreatedUser `
        -ErrorAction Stop

    # Display provisioning results
    Write-Host "`nEmployee created successfully." -ForegroundColor Green
    Write-Host "Name:       $FullName"
    Write-Host "Username:   $Username"
    Write-Host "Department: $DepartmentName"
    Write-Host "OU:         $OU"
    Write-Host "Group:      $Group"
    Write-Host "Status:     Enabled"
}
catch {
    Write-Host "`nOnboarding failed: $($_.Exception.Message)" -ForegroundColor Red

    # Keep incomplete accounts disabled
    if ($CreatedUser) {
        try {
            Disable-ADAccount -Identity $CreatedUser -ErrorAction Stop
            Write-Host "Incomplete account has been disabled." -ForegroundColor Yellow
        }
        catch {
            Write-Host "Account recovery failed. Manual review required." -ForegroundColor Red
        }
    }
}
finally {
    if ($Password) {
        $Password.Dispose()
        Remove-Variable Password -ErrorAction SilentlyContinue
    }
}
