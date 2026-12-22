# DISA STIG-Aligned Security Hardening

## Overview

This project demonstrates security assessment, configuration hardening,
automated remediation, and verification within an isolated Windows
enterprise domain environment.

The project applies selected STIG-aligned security practices without
claiming complete DISA STIG compliance or formal accreditation.

## Environment

| Component | Configuration |
|---|---|
| Domain Controller | Windows Server 2025 |
| Workstation | Windows 11 Pro |
| Domain | corp.lab |
| Virtualization | Oracle VirtualBox |
| Network | Isolated internal network |
| Automation | Windows PowerShell |

## Security Hardening Implemented

| Security Control | Previous Configuration | Hardened Configuration |
|---|---|---|
| Minimum password length | 7 characters | 14 characters |
| Account lockout threshold | 5 attempts | 3 attempts |
| Firewall inbound policy | Not explicitly configured | Block |
| Firewall outbound policy | Not explicitly configured | Allow |
| Firewall logging | Baseline not recorded | Allowed and blocked traffic |
| Firewall log capacity | Baseline not recorded | 16 MB |
| SMB encryption | Not enforced globally | Required on departmental shares |
| Enterprise Admins membership | 1 account | 0 accounts |
| Schema Admins membership | 1 account | 0 accounts |
| Server security event log | 128 MB | 1024 MB |
| Server application event log | 20 MB | 64 MB |
| Server system event log | 20 MB | 64 MB |
| Workstation PUA protection | Audit mode | Enabled |
| Workstation security event log | 20 MB | 1024 MB |

## Domain Password Policy

The domain password policy was hardened using PowerShell while
preserving existing password complexity, history, expiration,
and lockout duration settings.

![Domain Password Policy](screenshots/01-hardened-domain-password-policy.png)

## Windows Firewall

All three firewall profiles were configured with explicit inbound
blocking, outbound allowance, and connection logging.

Existing firewall rules were preserved to maintain domain services.

![Firewall Configuration](screenshots/02-hardened-firewall-configuration.png)

## Microsoft Defender

Microsoft Defender protection settings were configured and verified,
including real-time monitoring, behavior monitoring, download scanning,
script scanning, archive scanning, and PUA protection.

![Defender Configuration](screenshots/03-hardened-defender-configuration.png)

## SMB Security

SMBv1 remained disabled, SMB signing remained required, and encryption
was enabled on the IT, Finance, and HR departmental shares.

Administrative SMB connections negotiated SMB 3.1.1 with encryption.

Standard employee testing confirmed that an IT employee could access
the IT share but could not access Finance or HR.

Direct inspection of SMB encryption under the standard employee
account was restricted by Windows permissions.

![SMB Configuration](screenshots/04-hardened-smb-configuration.png)

![Client Access Verification](screenshots/05-encrypted-smb-client-verification.png)

## Administrative Privilege Hardening

The renamed built-in Administrator account was identified and reviewed.

Permanent Enterprise Admins and Schema Admins memberships were removed
while Domain Admins membership was retained.

This reduced standing privileges without removing domain administrative
access. Complete administrative account separation was outside the
scope of this assessment.

![Administrative Privileges](screenshots/06-hardened-administrative-privileges.png)

## Advanced Security Auditing

Success and failure auditing were configured for nine subcategories:

- User Account Management
- Security Group Management
- Computer Account Management
- Logon
- Credential Validation
- Audit Policy Change
- Sensitive Privilege Use
- Kerberos Authentication Service
- Kerberos Service Ticket Operations

![Advanced Audit Policy](screenshots/07-hardened-advanced-audit-policy.png)

## Event Log Hardening

Security, System, and Application event log capacities were increased.

Existing circular retention was preserved. No event logs were cleared.

![Event Log Configuration](screenshots/08-hardened-event-log-configuration.png)

## Server Security Assessment

| Metric | Result |
|---|---|
| Controls assessed | 20 |
| Passed | 19 |
| Findings | 1 |
| Pass rate | 95% |

![Server Assessment](screenshots/09-consolidated-security-assessment.png)

## Configuration Persistence

Security settings were reassessed following a Group Policy refresh
attempt. All nine selected audit policies and all three departmental
share encryption settings remained configured.

![Configuration Persistence](screenshots/10-security-configuration-persistence.png)

## Windows 11 Security Assessment

The workstation was assessed against 14 selected security controls.

The initial assessment identified three findings:

- PUA protection configured in audit mode.
- Outdated Defender security intelligence.
- Insufficient Security event log capacity.

![Workstation Baseline](screenshots/11-windows11-security-baseline.png)

PUA protection was enabled and Security event log capacity was
increased to 1024 MB using PowerShell.

![Workstation Remediation](screenshots/12-windows11-security-remediation.png)

| Metric | Before | After |
|---|---:|---:|
| Controls assessed | 14 | 14 |
| Passed | 11 | 13 |
| Findings | 3 | 1 |
| Pass rate | 78.6% | 92.9% |

![Final Workstation Assessment](screenshots/13-windows11-final-security-assessment.png)

## Combined Assessment Results

| Machine | Controls | Passed | Findings | Pass Rate |
|---|---:|---:|---:|---:|
| DC01 | 20 | 19 | 1 | 95% |
| CLIENT01 | 14 | 13 | 1 | 92.9% |
| Combined | 34 | 32 | 2 | 94.1% |

These percentages represent selected security assessment targets,
not overall DISA STIG compliance.

## Outstanding Findings

### Outdated Microsoft Defender Security Intelligence

- Affected systems: DC01 and CLIENT01
- Status: Open - remediation deferred
- Assessment target: Signatures no more than seven days old
- Reason: Isolated, non-production test environment

DC01 reported a signature age of 70 days during assessment.
CLIENT01 also failed the selected signature currency check.

Updates were intentionally deferred for this lab. These findings
remain open and are not classified as compliant or not applicable.

### Offline Remediation Procedure

The following procedure was documented but not performed:

1. Download the appropriate Microsoft Defender security intelligence
   update from the official Microsoft website:

   https://www.microsoft.com/en-us/wdsi/defenderupdates

2. Select the update matching the target operating system architecture.
3. Verify the downloaded executable's Microsoft digital signature.
4. Transfer the update through an approved shared folder.
5. Execute the update with administrative privileges.
6. Verify the installed signature version, date, and age.
7. Rerun the security assessment and confirm the finding is resolved.

Example installation and verification commands:

```powershell
Start-Process "C:\Scripts\mpam-fe.exe" -Wait

Get-MpComputerStatus |
Select-Object AntivirusSignatureVersion,
AntivirusSignatureAge,
AntivirusSignatureLastUpdated |
Format-Table -AutoSize
```

Production systems should maintain current security intelligence
through an approved and monitored update mechanism.

## PowerShell Assessment Automation

Two reusable assessment scripts were developed:

| Script | Purpose |
|---|---|
| [Test-ServerSecurity.ps1](scripts/Test-ServerSecurity.ps1) | Assess 20 server security controls |
| [Test-WorkstationSecurity.ps1](scripts/Test-WorkstationSecurity.ps1) | Assess 14 workstation security controls |

Both scripts provide:

- Read-only security assessments.
- Individual control evaluation.
- Pass, finding, and error reporting.
- Compact console output.
- Optional CSV export.

### Usage

Execute the appropriate script from an elevated PowerShell session
on the target system.

```powershell
.\Test-ServerSecurity.ps1
```

```powershell
.\Test-WorkstationSecurity.ps1
```

Optional CSV export:

```powershell
.\Test-ServerSecurity.ps1 -ExportPath "C:\Scripts\Server-Assessment.csv"
```

```powershell
.\Test-WorkstationSecurity.ps1 -ExportPath "C:\Scripts\Workstation-Assessment.csv"
```

The server script requires the Active Directory PowerShell module.
Script execution must follow the organization's approved execution
policy and script trust requirements.

## Assessment Reports

- [DC01 Security Assessment](assessments/DC01-Security-Assessment.csv)
- [CLIENT01 Security Assessment](assessments/CLIENT01-Security-Assessment.csv)

## Technical Troubleshooting

During SMB configuration, default CIM communication encountered
an account-to-security-identifier mapping issue.

An explicit DCOM CIM session was used successfully to configure
and verify departmental share encryption.

The underlying default CIM communication issue was not resolved.

## Skills Demonstrated

- Windows Server security administration
- Active Directory security hardening
- Domain password and lockout policy management
- Windows Defender administration
- Windows Firewall configuration
- SMB encryption and access control
- Administrative privilege management
- Advanced security auditing
- Windows event log administration
- PowerShell automation
- Security assessment and remediation
- CSV reporting
- Security finding documentation
- Configuration verification

## Assessment Limitations

This project demonstrates selected STIG-aligned security practices
within a controlled lab environment.

A complete benchmark assessment, formal STIG rule mapping,
production accreditation, and comprehensive vulnerability scanning
were outside the project scope.

Two Defender signature findings remain open.

