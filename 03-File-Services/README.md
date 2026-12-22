# Enterprise IT Lab - File Services

## Project Overview

Implemented centralized Windows file services using SMB shares, NTFS permissions, and Active Directory security groups to support departmental resource segregation and least-privilege access.

## Environment

| Component | Configuration |
|---|---|
| File Server | DC01 |
| Server Operating System | Windows Server 2025 |
| Active Directory Domain | corp.lab |
| Client Workstation | CLIENT01 |
| Client Operating System | Windows 11 Pro |
| File Sharing Protocol | SMB |
| File System | NTFS |
| Access Control | Active Directory Security Groups |

## 1. SMB Share Configuration

Configured three departmental SMB shares to provide centralized network storage.

| Share | Local Path | Network Path |
|---|---|---|
| Finance | C:\Shares\Finance | \\DC01\Finance |
| HR | C:\Shares\HR | \\DC01\HR |
| IT | C:\Shares\IT | \\DC01\IT |

Verified that all three shares reported an online state.

![SMB Share Configuration](screenshots/01-smb-share-configuration.png)

## 2. SMB Share Permissions

Implemented group-based authorization at the SMB share level.

| Share | Security Group | Permission |
|---|---|---|
| Finance | Domain Admins | Full |
| Finance | GG_Finance_Users | Change |
| HR | Domain Admins | Full |
| HR | GG_HR_Users | Change |
| IT | Domain Admins | Full |
| IT | GG_IT_Users | Change |

No broad access grants for Everyone, Domain Users, or Authenticated Users were present in the verified share permissions.

![SMB Share Permissions](screenshots/02-smb-share-permissions.png)

## 3. NTFS Folder Permissions

Configured explicit filesystem permissions to provide an additional layer of access control.

| Folder | Account | Permission |
|---|---|---|
| Finance | SYSTEM | Full Control |
| Finance | Administrators | Full Control |
| Finance | GG_Finance_Users | Modify |
| HR | SYSTEM | Full Control |
| HR | Administrators | Full Control |
| HR | GG_HR_Users | Modify |
| IT | SYSTEM | Full Control |
| IT | Administrators | Full Control |
| IT | GG_IT_Users | Modify |

Verified that all nine displayed access control entries were explicitly assigned rather than inherited.

Effective network access is governed by both SMB share permissions and NTFS permissions.

![NTFS Folder Permissions](screenshots/03-ntfs-folder-permissions.png)

## 4. Authorized Departmental Access

Tested network share access from a domain-joined Windows 11 workstation using a standard IT user account.

Successfully enumerated the assigned IT network share without administrative elevation.

![Authorized Departmental Access](screenshots/04-authorized-departmental-access.png)

## 5. Unauthorized Departmental Access

Attempted to access Finance and Human Resources network shares using the same IT user account.

Both unauthorized access attempts were denied.

![Unauthorized Departmental Access](screenshots/05-unauthorized-departmental-access.png)

## 6. File Permission Testing

Validated effective file management permissions using a standard IT user account.

| Operation | Result |
|---|---|
| File Creation | Passed |
| File Reading | Passed |
| File Modification | Passed |
| File Deletion | Passed |

Used a uniquely named temporary file to avoid overwriting existing data. Removed the test file after successful verification.

![File Permission Testing](screenshots/06-file-permission-testing.png)

## 7. Finance Department Access Verification

Verified that a standard Finance user could access the Finance share while being denied access to IT and Human Resources resources.

![Finance Access Verification](screenshots/07-finance-access-verification.png)

## 8. Human Resources Access Verification

Verified that a standard Human Resources user could access the HR share while being denied access to Finance and IT resources.

![HR Access Verification](screenshots/08-hr-access-verification.png)

## Departmental Access Validation Matrix

| User Department | IT Share | Finance Share | HR Share |
|---|---|---|---|
| IT | Granted | Denied | Denied |
| Finance | Denied | Granted | Denied |
| Human Resources | Denied | Denied | Granted |

All nine directory access tests produced the expected results.

Testing was performed using one standard domain user account from each department.

## Troubleshooting

During administrative verification, default CIM queries returned error 0x80070534, indicating an account name and security identifier mapping failure.

Diagnostic investigation included:

- Legacy SMB share enumeration
- Active Directory security group SID resolution
- Windows service status verification
- General CIM queries
- Legacy WMI queries
- WMI repository integrity verification
- Explicit DCOM-based CIM sessions

An explicit DCOM-based CIM session successfully retrieved SMB share configurations and permissions.

The workaround required no permanent changes to firewall rules, services, permissions, or network configurations.

The underlying cause of the default CIM failure remains unconfirmed.

## Security Considerations

- Least-privilege access control
- Departmental resource segregation
- Group-based authorization
- Combined SMB and NTFS permissions
- Standard user access testing
- Authorized and unauthorized access validation
- Temporary test file cleanup
- Isolated virtual lab environment
- Fictional employee accounts
- Credentials excluded from public documentation
- IP addresses, MAC addresses, SIDs, and GUIDs omitted

## Technical Skills Demonstrated

- Windows Server file services administration
- SMB share configuration
- NTFS access control management
- Active Directory security group integration
- Role-based access control
- Least-privilege implementation
- PowerShell administration
- WMI and CIM troubleshooting
- DCOM-based management
- Effective permission testing
- Technical documentation

## Validation Summary

| Validation | Result |
|---|---|
| Departmental SMB shares | 3 online |
| SMB permission entries | 6 verified |
| NTFS permission entries | 9 verified |
| Authorized directory access tests | 3 of 3 passed |
| Unauthorized directory access tests | 6 of 6 blocked |
| Total departmental access tests | 9 of 9 passed |
| IT user file operation tests | 4 of 4 passed |
| Temporary test file cleanup | Passed |
| DCOM management workaround | Verified |

## Testing Limitations

File creation, reading, modification, and deletion were tested using the IT account only. Finance and Human Resources testing verified directory access and cross-department access restrictions.

The default CIM management error remains unresolved, although the DCOM workaround was verified successfully.
