# Enterprise IT Infrastructure and Security Lab

## Project Overview

Designed, deployed, administered, and secured a virtualized Windows
enterprise environment to demonstrate practical systems administration,
infrastructure management, identity management, security hardening,
and PowerShell automation.

The environment simulates an organization with IT, Finance, and
Human Resources departments operating within a centralized
Active Directory domain.

## Project Statistics

| Deliverable | Total |
|---|---:|
| Documented technical projects | 7 |
| Technical screenshots | 56 |
| PowerShell automation scripts | 5 |
| Security assessment reports | 2 |
| Security controls assessed | 34 |
| Security controls passed | 32 |
| Open security findings | 2 |

## Technical Environment

| Technology | Implementation |
|---|---|
| Hypervisor | Oracle VirtualBox |
| Server operating system | Windows Server 2025 |
| Client operating system | Windows 11 Pro |
| Directory services | Active Directory Domain Services |
| Domain | corp.lab |
| DNS | Windows DNS Server |
| File services | SMB and NTFS |
| Endpoint security | Microsoft Defender |
| Network security | Windows Defender Firewall |
| Configuration management | Group Policy |
| Automation | Windows PowerShell |
| Security framework | Selected DISA STIG-aligned practices |

## Network Architecture

```mermaid
flowchart TD
    NET["Isolated Virtual Network"]
    NET --- DC["DC01 - Windows Server 2025"]
    NET --- CLIENT["CLIENT01 - Windows 11 Pro"]
    DC --- AD["Active Directory and DNS"]
    DC --- GPO["Group Policy"]
    DC --- SMB["Departmental File Shares"]
    SMB --- IT["IT"]
    SMB --- FIN["Finance"]
    SMB --- HR["Human Resources"]
```

## Project Documentation

| Section | Description |
|---|---|
| [01 - Infrastructure](01-Infrastructure/README.md) | Virtual machines, network configuration, domain controller deployment and domain connectivity |
| [02 - Active Directory](02-Active-Directory/README.md) | Organizational units, user accounts, security groups and identity administration |
| [03 - File Services](03-File-Services/README.md) | Departmental SMB shares, NTFS permissions and role-based access control |
| [04 - Group Policy](04-Group-Policy/README.md) | Centralized workstation security configuration and policy verification |
| [05 - Security and Auditing](05-Security-and-Auditing/README.md) | Authentication auditing, account lockout testing and security event investigation |
| [06 - PowerShell Automation](06-PowerShell-Automation/README.md) | Automated employee onboarding, offboarding and Active Directory reporting |
| [07 - Security Hardening](07-STIG-Hardening/README.md) | Security assessments, configuration remediation, verification and finding documentation |

## PowerShell Automation

| Script | Function |
|---|---|
| [New-Employee.ps1](06-PowerShell-Automation/scripts/New-Employee.ps1) | Automated user provisioning, OU placement and departmental group assignment |
| [Disable-Employee.ps1](06-PowerShell-Automation/scripts/Disable-Employee.ps1) | Account disabling, group removal, OU relocation and activity logging |
| [Get-ADUserReport.ps1](06-PowerShell-Automation/scripts/Get-ADUserReport.ps1) | Active Directory account, membership and password status reporting |
| [Test-ServerSecurity.ps1](07-STIG-Hardening/scripts/Test-ServerSecurity.ps1) | Automated server security assessment |
| [Test-WorkstationSecurity.ps1](07-STIG-Hardening/scripts/Test-WorkstationSecurity.ps1) | Automated workstation security assessment |

## Security Assessment Results

| System | Controls | Passed | Findings | Pass Rate |
|---|---:|---:|---:|---:|
| DC01 | 20 | 19 | 1 | 95% |
| CLIENT01 | 14 | 13 | 1 | 92.9% |
| Combined | 34 | 32 | 2 | 94.1% |

### Assessment Reports

- [Server Security Assessment](07-STIG-Hardening/assessments/DC01-Security-Assessment.csv)
- [Workstation Security Assessment](07-STIG-Hardening/assessments/CLIENT01-Security-Assessment.csv)

Both remaining findings concern outdated Microsoft Defender security
intelligence. Remediation was intentionally deferred within the
isolated, non-production lab environment.

The remediation procedure is documented in the security hardening
section.

The assessment percentages represent selected security controls,
not formal DISA STIG compliance.

## Technical Skills Demonstrated

### Infrastructure Administration

- Windows Server deployment and configuration
- Windows 11 enterprise administration
- Virtual machine provisioning
- IPv4 network configuration
- DNS configuration and troubleshooting
- Domain connectivity verification

### Identity and Access Management

- Active Directory Domain Services
- Organizational unit design
- User account lifecycle management
- Security group administration
- Role-based access control
- Administrative privilege management

### Security Administration

- Domain password and lockout policies
- Group Policy security configuration
- Microsoft Defender administration
- Windows Firewall configuration
- SMB signing and encryption
- Advanced security auditing
- Windows event log administration
- Security assessment and remediation

### Automation and Reporting

- PowerShell scripting
- Automated employee provisioning
- Automated employee offboarding
- Administrative activity logging
- Active Directory reporting
- Automated security assessments
- CSV report generation
- Technical documentation

## Troubleshooting Experience

Technical issues investigated throughout the project included:

- Domain connectivity and DNS resolution
- Group Policy application
- Departmental file share permissions
- Account lockout and authentication failures
- PowerShell execution policy restrictions
- CIM communication and security identifier mapping
- VirtualBox shared folder configuration

Troubleshooting procedures, verified outcomes, workarounds,
and unresolved limitations are documented within the relevant
project sections.

## Project Scope

This project was developed in an isolated virtual lab using
test accounts and simulated organizational departments.

It demonstrates hands-on enterprise IT administration and
security practices without modifying production infrastructure.

Formal compliance certification, comprehensive vulnerability
scanning, and production accreditation were outside the
project scope.

