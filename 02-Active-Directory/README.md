# Enterprise IT Lab - Active Directory

## Project Overview

Designed and implemented an Active Directory environment to support centralized identity management, departmental organization, group-based authorization, workstation administration, and employee lifecycle management.

## Environment

| Component | Configuration |
|---|---|
| Operating System | Windows Server 2025 |
| Domain Controller | DC01 |
| Active Directory Domain | corp.lab |
| NetBIOS Name | CORP |
| Domain Functional Level | Windows Server 2016 |
| Client Operating System | Windows 11 Pro |

## 1. Active Directory Domain Configuration

Deployed an Active Directory domain and forest. Verified the DNS domain name, NetBIOS name, forest configuration, and domain functional level using PowerShell.

![Domain Configuration](screenshots/01-domain-configuration.png)

## 2. Organizational Unit Hierarchy

Implemented a structured organizational unit hierarchy to support departmental administration, workstation management, targeted Group Policy deployment, and employee offboarding.

Created dedicated organizational units for:

- Departments
- Finance
- Human Resources
- IT
- Disabled Users
- Security Groups
- Servers
- Service Accounts
- Workstations

![Organizational Unit Hierarchy](screenshots/02-organizational-unit-hierarchy.png)

## 3. Departmental Security Groups

Created global security groups to support role-based access control and centralized resource authorization.

| Security Group | Category | Scope |
|---|---|---|
| GG_IT_Users | Security | Global |
| GG_Finance_Users | Security | Global |
| GG_HR_Users | Security | Global |

![Departmental Security Groups](screenshots/03-departmental-security-groups.png)

## 4. Domain User Account Provisioning

Provisioned fictional employee accounts using standardized naming conventions and departmental organizational unit placement.

Verified six enabled departmental user accounts using PowerShell.

![Domain User Accounts](screenshots/04-domain-user-accounts.png)

## 5. Security Group Membership Management

Assigned departmental users to their respective security groups and verified direct group memberships.

| Department | Group Members |
|---|---|
| IT | 3 |
| Finance | 2 |
| Human Resources | 1 |
| Total | 6 |

This configuration supports centralized authorization and departmental resource segregation.

![Security Group Memberships](screenshots/05-security-group-memberships.png)

## 6. Workstation Management

Placed the domain-joined Windows 11 Pro workstation within a dedicated Workstations organizational unit.

Verified computer account status, operating system, and organizational unit placement.

This structure supports targeted computer policies and centralized workstation administration.

![Workstation Organizational Unit](screenshots/06-workstation-organizational-unit.png)

## 7. Employee Offboarding

Implemented a dedicated Disabled Users organizational unit to separate deactivated accounts from active departmental users.

Verified that two test accounts were disabled and retained within the designated organizational unit.

Account retention preserves directory objects for administrative review rather than immediately deleting them.

![Disabled User Accounts](screenshots/07-disabled-user-accounts.png)

## Security Considerations

- Role-based access control
- Departmental security group assignments
- Separation of active and disabled accounts
- Structured organizational unit management
- Centralized identity administration
- Fictional employee accounts
- Credentials excluded from public documentation
- IP addresses, MAC addresses, SIDs, and GUIDs omitted

## Technical Skills Demonstrated

- Active Directory Domain Services
- Identity and access management
- Organizational unit administration
- User account provisioning
- Security group administration
- Role-based access control
- Computer account management
- Employee onboarding and offboarding
- PowerShell administration
- Technical documentation

## Validation Summary

| Validation | Result |
|---|---|
| Active Directory domain configuration | Passed |
| Custom organizational units | 9 verified |
| Departmental security groups | 3 verified |
| Enabled departmental accounts | 6 verified |
| Departmental group memberships | 6 verified |
| Workstation organizational unit placement | Passed |
| Disabled employee accounts | 2 verified |

All documented configurations were verified through Active Directory Users and Computers or PowerShell within the lab environment.
