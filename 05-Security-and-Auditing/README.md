

# Enterprise IT Lab - Security and Auditing



## Project Overview



Implemented and validated centralized security policies, authentication auditing, account lockout enforcement, and administrative account recovery within an isolated Windows enterprise lab environment.



The project demonstrates Active Directory security administration, Group Policy management, Windows Security event analysis, PowerShell administration, and authentication troubleshooting.



## Environment



| Component | Configuration |

|---|---|

| Domain Controller | DC01 |

| Server Operating System | Windows Server 2025 |

| Workstation | CLIENT01 |

| Client Operating System | Windows 11 Pro |

| Active Directory Domain | corp.lab |

| Virtualization Platform | Oracle VirtualBox |

| Administration Tools | PowerShell, Group Policy Management, Active Directory |



## 1. Domain Password Policy



Reviewed the centralized domain password policy using Active Directory PowerShell.



| Policy | Configured Value |

|---|---|

| Minimum Password Length | 7 characters |

| Password Complexity | Enabled |

| Password History | 24 passwords |

| Minimum Password Age | 1 day |

| Maximum Password Age | 42 days |

| Reversible Encryption | Disabled |



![Domain Password Policy](screenshots/01-domain-password-policy.png)



These values represent the observed lab configuration and are not presented as a modern production security baseline.



## 2. Domain Account Lockout Policy



Configured and verified domain account lockout settings through Group Policy.



| Policy | Configured Value |

|---|---|

| Account Lockout Threshold | 5 failed attempts |

| Account Lockout Duration | 15 minutes |

| Account Lockout Observation Window | 15 minutes |



![Domain Account Lockout Policy](screenshots/02-domain-account-lockout-policy.png)



## 3. Advanced Audit Policy Configuration



Configured advanced audit policies through Group Policy Management.



| Audit Subcategory | Configuration |

|---|---|

| Audit Logon | Success and Failure |

| Audit Account Lockout | Failure |



![Advanced Audit Policy Configuration](screenshots/03-advanced-audit-policy-configuration.png)



## 4. Workstation Audit Policy Verification



Verified effective audit settings on CLIENT01 using the Windows auditpol utility.



Commands used:



```powershell

auditpol /get /subcategory:"Logon"

auditpol /get /subcategory:"Account Lockout"

```



Both configured audit subcategories were verified successfully.



![Workstation Audit Policy Verification](screenshots/04-workstation-audit-policy-verification.png)



## 5. Successful Authentication Event Analysis



Retrieved Windows Security Event ID 4624 using PowerShell.



Verified three successful cached interactive logon events associated with domain user accounts.



| Event Property | Observed Value |

|---|---|

| Event ID | 4624 |

| Logon Type | 11 |

| Authentication Result | Successful |

| Authentication Method | Cached Interactive Logon |



![Successful Authentication Event](screenshots/05-successful-authentication-event.png)



Cached interactive logons demonstrate successful workstation authentication using cached credentials rather than live domain controller authentication.



## 6. Failed Authentication Event Analysis



Retrieved Windows Security Event ID 4625 and analyzed authentication failure codes.



| Error Code | Description |

|---|---|

| 0xC000006D | Invalid authentication information |

| 0xC0000064 | Specified user account does not exist |

| 0xC000005E | No logon servers available |



![Failed Authentication Event](screenshots/06-failed-authentication-event.png)



This analysis demonstrates the ability to distinguish account identification failures from authentication service availability issues.



## 7. Controlled Account Lockout Testing



Created a dedicated, non-administrative Active Directory test account named lockout.test.



Conducted controlled authentication failure testing to validate the configured account lockout threshold.



| Validation | Result |

|---|---|

| Initial Bad Password Count | 0 |

| Failed Password Count | 5 |

| Account Enabled | True |

| Account Locked Out | True |

| Lockout Threshold Enforcement | Verified |



![Account Lockout Verification](screenshots/07-account-lockout-verification.png)



## 8. Domain Controller Account Lockout Auditing



Verified that User Account Management success auditing was enabled on DC01.



Retrieved Windows Security Event ID 4740 following the controlled account lockout.



| Event Property | Observed Value |

|---|---|

| Event ID | 4740 |

| Affected Account | lockout.test |

| Caller Computer | DC01 |

| Event Result | Account Locked Out |



![Domain Controller Lockout Event](screenshots/08-domain-controller-lockout-event.png)



## 9. Administrative Account Recovery



Used the Active Directory Unlock-ADAccount cmdlet as the administrative recovery procedure for the dedicated test account.



```powershell

Unlock-ADAccount -Identity "lockout.test"

```



The recovery procedure includes comparing the account lockout state before and after the administrative operation.



![Administrative Account Recovery](screenshots/09-administrative-account-recovery.png)



## 10. Authentication Troubleshooting



### Incident



The initial workstation-based runas authentication test stalled and did not increment the domain controller's bad-password counter.



### Diagnostic Process



Verified TCP connectivity between CLIENT01 and DC01.



| Port | Service | Result |

|---|---|---|

| 53 | DNS | Passed |

| 88 | Kerberos | Passed |

| 389 | LDAP | Passed |

| 445 | SMB | Passed |



Verified the Active Directory secure channel.



```powershell

Test-ComputerSecureChannel -Verbose

```



The secure channel returned True.



### Workaround



Used the .NET System.DirectoryServices.AccountManagement PrincipalContext class to perform direct credential validation against DC01.



The alternative method successfully incremented the bad-password counter and triggered the configured account lockout threshold.



The underlying cause of the original runas issue remains unresolved.



## Security Considerations



- Centralized domain password policy management

- Account lockout protection

- Successful and failed logon auditing

- Domain controller account management auditing

- Dedicated non-administrative test account

- Controlled authentication failure testing

- Administrative account recovery procedures

- Filtered security event reporting

- Isolated virtual lab environment

- Credentials excluded from public documentation

- Unique system identifiers excluded from documented event output



## Technical Skills Demonstrated



- Active Directory security administration

- Group Policy Management

- Domain password policy administration

- Account lockout policy administration

- Advanced Windows audit policy configuration

- Windows Security event analysis

- PowerShell event log querying

- XML event data extraction

- Authentication failure code analysis

- Active Directory secure channel verification

- TCP service connectivity testing

- .NET directory services credential validation

- Administrative account recovery procedures

- Incident troubleshooting

- Technical documentation



## Validation Summary



| Validation | Result |

|---|---|

| Domain Password Policy | Verified |

| Account Lockout Policy | Verified |

| Advanced Audit Policy Configuration | Verified |

| Effective Workstation Audit Policies | Verified |

| Successful Cached Logon Events | 3 verified |

| Failed Authentication Events | 3 verified |

| Account Lockout Enforcement | Passed |

| Domain Controller Event ID 4740 | Verified |

| Administrative Account Recovery | Evidence pending review |

| Domain Service TCP Connectivity | 4 of 4 passed |

| Active Directory Secure Channel | Healthy |



## Testing Limitations



Successful workstation authentication events were cached interactive logons.



The original workstation runas issue was not resolved. Direct domain controller credential validation provided a successful alternative for account lockout testing.



Automatic account unlock timing was not independently tested.



Administrative account recovery evidence requires review before marking the recovery operation as verified.



This project demonstrates selected enterprise security administration practices and does not constitute a complete production security baseline or formal compliance assessment.




