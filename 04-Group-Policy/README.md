# Enterprise IT Lab - Group Policy



## Project Overview



Implemented centralized workstation security management using Active Directory Group Policy. Configured, deployed, and verified workstation security settings within an isolated enterprise lab environment.



## Environment



| Component | Configuration |

|---|---|

| Domain Controller | DC01 |

| Server Operating System | Windows Server 2025 |

| Active Directory Domain | corp.lab |

| Client Workstation | CLIENT01 |

| Client Operating System | Windows 11 Pro |

| Management Tool | Group Policy Management |

| Target Organizational Unit | Workstations |

| Custom GPO | GPO-Workstation-Security-Baseline |



## 1. Group Policy Object Inventory



Created a dedicated workstation security baseline while retaining the default Active Directory policies.



| Group Policy Object | Status |

|---|---|

| Default Domain Controllers Policy | AllSettingsEnabled |

| Default Domain Policy | AllSettingsEnabled |

| GPO-Workstation-Security-Baseline | AllSettingsEnabled |



Verified the Group Policy inventory using PowerShell.



![Group Policy Inventory](screenshots/01-group-policy-inventory.png)



## 2. Workstation GPO Linking



Linked the workstation security baseline to the Workstations organizational unit to provide targeted policy deployment.



| Property | Configuration |

|---|---|

| Target OU | Workstations |

| GPO Link Enabled | True |

| Enforced | False |

| Link Order | 1 |



This design separates workstation-specific policy deployment from domain controller policy administration.



![Workstation GPO Linking](screenshots/02-workstation-gpo-linking.png)



## 3. Inactivity Timeout Policy Configuration



Configured a centralized workstation inactivity limit to reduce the risk of unauthorized access to unattended computers.



Policy configuration path:



Computer Configuration > Policies > Windows Settings > Security Settings > Local Policies > Security Options



| Setting | Configuration |

|---|---|

| Policy | Interactive logon: Machine inactivity limit |

| Policy Defined | Yes |

| Inactivity Limit | 900 seconds |

| Equivalent Duration | 15 minutes |



![Inactivity Timeout Policy](screenshots/03-inactivity-timeout-policy.png)



## 4. Workstation Inactivity Timeout Verification



Verified the configured inactivity timeout on CLIENT01 through PowerShell registry inspection.



Registry location:



`HKLM:\\SOFTWARE\\Microsoft\\Windows\\CurrentVersion\\Policies\\System`



Registry value:



`InactivityTimeoutSecs`



| Validation | Result |

|---|---|

| Expected Value | 900 |

| Actual Value | 900 |

| Configuration Match | True |



The workstation registry contained the expected security configuration.



![Inactivity Timeout Verification](screenshots/04-inactivity-timeout-verification.png)



## 5. Microsoft Defender Policy Configuration



Configured the workstation security baseline to disable the policy that turns off Microsoft Defender Antivirus.



Policy configuration path:



Computer Configuration > Policies > Administrative Templates > Windows Components > Microsoft Defender Antivirus



| Setting | Configuration |

|---|---|

| Policy | Turn off Microsoft Defender Antivirus |

| Policy State | Disabled |



The intended behavior is to keep Microsoft Defender Antivirus enabled.



Microsoft recommends leaving this particular policy unconfigured, as stated in the policy help text. This configuration documents the existing lab implementation and is not presented as a universal production recommendation.



![Microsoft Defender Policy](screenshots/05-microsoft-defender-policy.png)



## 6. Microsoft Defender Operational Verification



Used the Get-MpComputerStatus PowerShell command to verify endpoint protection status on CLIENT01.



| Protection Component | Status |

|---|---|

| Antimalware Service | Enabled |

| Antivirus Protection | Enabled |

| Antispyware Protection | Enabled |

| Real-Time Protection | Enabled |

| Behavior Monitoring | Enabled |

| On-Access Protection | Enabled |



All six tested protection status indicators returned True.



![Microsoft Defender Verification](screenshots/06-microsoft-defender-verification.png)



## 7. Workstation Group Policy Application



Verified computer policy application using the gpresult command.



Confirmed that the following policies were reported as applied:



- GPO-Workstation-Security-Baseline

- Default Domain Policy



![Workstation GPO Application](screenshots/07-workstation-gpo-application.png)



## 8. Group Policy Troubleshooting



### Incident



The initial Group Policy report returned N/A for applied Group Policy Objects and computer security group memberships.



The workstation reported a previous policy application timestamp and identified DC01 as the policy source.



### Diagnostic Process



1\. Inspected the complete computer Group Policy report.

2\. Verified workstation organizational unit placement.

3\. Tested the Active Directory secure channel.

4\. Confirmed that the secure channel was healthy.

5\. Performed a targeted computer Group Policy refresh.

6\. Rechecked applied Group Policy Objects.



### Commands Used



```powershell

Test-ComputerSecureChannel -Verbose



gpupdate /target:computer /force



gpresult /r /scope computer

```



### Resolution



The computer policy refresh completed successfully. Subsequent Group Policy reporting displayed the workstation security baseline and Default Domain Policy.



No domain trust repairs, firewall modifications, permission changes, or GPO configuration changes were required.



The underlying cause of the initial incomplete reporting remains unconfirmed.



## Security Considerations



- Targeted workstation security policy deployment

- Centralized security configuration management

- Automatic inactive session locking configuration

- Endpoint antivirus protection

- Real-time threat monitoring

- Domain secure channel verification

- Read-only configuration inspection

- Controlled troubleshooting procedures

- Isolated virtual lab environment

- Credentials excluded from documentation

- IP addresses, MAC addresses, SIDs, and GUIDs omitted from documentation



## Technical Skills Demonstrated



- Active Directory Group Policy administration

- Group Policy Management Console

- Group Policy Object creation and linking

- Organizational unit-based policy targeting

- Windows workstation security configuration

- Windows registry inspection

- Microsoft Defender administration

- PowerShell administration

- Group Policy troubleshooting

- Domain secure channel verification

- Resultant Set of Policy reporting

- Technical documentation



## Validation Summary



| Validation | Result |

|---|---|

| Group Policy Objects | 3 verified |

| Workstation GPO Link | Enabled |

| Inactivity Policy Configuration | 900 seconds |

| Workstation Registry Verification | Passed |

| Microsoft Defender Policy Configuration | Verified |

| Microsoft Defender Status Checks | 6 of 6 enabled |

| Domain Secure Channel | Healthy |

| Computer Policy Refresh | Successful |

| Workstation Security Baseline Application | Verified |

| Default Domain Policy Application | Verified |



## Testing Limitations



The workstation inactivity timeout was verified through registry inspection. A timed session-lock test was not performed during this documentation phase.



Microsoft Defender operational status was verified, but antivirus signature freshness and malware detection effectiveness were not tested.



The underlying cause of the initial incomplete Group Policy reporting remains unconfirmed.



This project demonstrates selected workstation security controls and does not establish full compliance with any formal security framework.


