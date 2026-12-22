# 06 - PowerShell Automation

## Overview

This project demonstrates PowerShell automation for Active Directory
administration within an isolated enterprise lab environment.

The automation covers employee onboarding, employee offboarding,
security group management, account lifecycle management, and
administrative reporting.

## Environment

| Component | Configuration |
|---|---|
| Server | DC01 |
| Operating System | Windows Server 2025 |
| Domain | corp.lab |
| Directory Service | Active Directory Domain Services |
| Automation Language | PowerShell |
| Module | ActiveDirectory |

## Automation Scripts

### Employee Onboarding

[New-Employee.ps1](scripts/New-Employee.ps1)

- Collects and validates employee information.
- Accepts passwords through secure input.
- Checks for duplicate accounts.
- Validates destination organizational units and groups.
- Creates accounts in a disabled state.
- Assigns departmental security group memberships.
- Requires password changes at first logon.
- Enables accounts after successful configuration.
- Attempts to disable incomplete accounts following failures.

### Employee Offboarding

[Disable-Employee.ps1](scripts/Disable-Employee.ps1)

- Validates employee accounts.
- Checks for protected administrative accounts and groups.
- Requires administrator confirmation.
- Disables employee accounts.
- Removes direct non-primary group memberships.
- Moves accounts to the Disabled Users OU.
- Records timestamped administrative activity.
- Verifies final account status.

### Active Directory Reporting

[Get-ADUserReport.ps1](scripts/Get-ADUserReport.ps1)

Generates six CSV reports in timestamped directories:

| Report | Purpose |
|---|---|
| Enabled-Users.csv | Enabled account inventory |
| Disabled-Users.csv | Disabled account inventory |
| Group-Memberships.csv | Departmental group membership |
| Password-Expiration.csv | Password expiration information |
| Password-Status.csv | Password security attributes |
| Account-Summary.csv | Consolidated account statistics |

## Security Controls

- Secure password collection using SecureString.
- No hardcoded credentials in reviewed source code.
- Duplicate account prevention.
- Privileged account protection.
- Administrative confirmation before offboarding.
- Account preservation instead of automatic deletion.
- Timestamped administrative logging.
- Error handling and account state verification.

## Functional Testing

The account autotest.test was used to demonstrate the employee
account lifecycle.

| Test | Result |
|---|---|
| Employee account creation | Passed |
| Department assignment | Passed |
| Organizational unit placement | Passed |
| Security group assignment | Passed |
| Account activation | Passed |
| Password change requirement | Passed |
| Employee account disabling | Passed |
| Direct group membership removal | Passed |
| Disabled Users OU placement | Passed |
| Administrative logging | Passed |
| Generation of six CSV reports | Passed |

## Reporting Results

The reporting script generated the following lab statistics:

| Metric | Count |
|---|---:|
| Total accounts | 13 |
| Enabled accounts | 8 |
| Disabled accounts | 5 |
| Locked accounts | 0 |
| Expired passwords | 6 |
| Non-expiring passwords | 2 |
| Password not required | 1 |
| Department group memberships | 6 |

## Verification Evidence

### PowerShell Script Inventory

![Script inventory](screenshots/01-powershell-script-inventory.png)

### Automated Employee Onboarding

![Employee onboarding](screenshots/02-automated-user-onboarding.png)

### Automated Employee Offboarding

![Employee offboarding](screenshots/03-automated-user-offboarding.png)

### Automated Active Directory Reporting

![AD reporting](screenshots/04-automated-ad-reporting.png)

## Technical Limitations

- Successful onboarding and offboarding paths were verified.
- Failure recovery and privileged account blocking were not
  functionally tested.
- Reporting covers direct departmental group memberships.
- LastLogonDate is based on a replicated timestamp.
- Individual CSV records were not independently validated.
- Scripts are configured for the corp.lab environment.
- Generated reports and operational logs are excluded from
  the portfolio repository.

## Skills Demonstrated

- PowerShell scripting
- Active Directory administration
- Identity and access management
- Employee lifecycle automation
- Role-based access management
- Administrative reporting
- Security auditing
- Error handling
- Input validation
- Technical documentation
