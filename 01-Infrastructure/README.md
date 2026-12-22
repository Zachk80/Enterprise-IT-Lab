

# Enterprise IT Lab - Infrastructure



## Project Overview



Designed and deployed a virtualized Windows enterprise environment to develop practical systems administration, network management, identity management, and infrastructure security skills.



## Environment



| Component | Configuration |

|---|---|

| Hypervisor | Oracle VirtualBox |

| Server | Windows Server 2025 |

| Workstation | Windows 11 Pro |

| Domain | corp.lab |

| Domain Controller | DC01 |

| Client Workstation | CLIENT01 |

| Network | VirtualBox Internal Network |



## Network Architecture



The lab uses an internal virtual network to support communication between the domain controller and domain-joined workstation.



[View Network Topology](network-topology.md)



## 1. Windows Server Role Deployment



Installed and configured the following Windows Server roles:



- Active Directory Domain Services

- DNS Server

- File and Storage Services



Verified installed server roles using PowerShell.



![Installed Server Roles](screenshots/01-server-roles.png)



## 2. Domain Controller Configuration



Configured DC01 as a writable Active Directory domain controller and Global Catalog server.



Verified domain membership, forest configuration, operating system, and Global Catalog status.



![Domain Controller Configuration](screenshots/02-domain-controller.png)



## 3. Static Network Configuration



Configured static IPv4 addressing for the domain controller.



Verified that DHCP is disabled and the network interface is connected.



![Static Network Configuration](screenshots/03-static-ip-configuration.png)



## 4. Virtual Network Configuration



Configured VirtualBox internal networking to limit direct external network exposure.



Configured promiscuous mode to Deny.



![VirtualBox Network](screenshots/04-virtualbox-network.png)



Verified that Adapter 1 uses internal networking and that Adapters 2 through 4 are disabled on DC01.



![Network Adapter Verification](screenshots/04b-network-adapter-verification.png)



## 5. Client Domain Integration



Joined CLIENT01 to the Active Directory domain.



Verified domain membership and the workstation's secure channel using PowerShell.



![Client Domain Membership](screenshots/05-client-domain-membership.png)



## 6. DNS Configuration and Verification



Validated internal DNS resolution from CLIENT01.



Verified domain A record resolution and LDAP SRV record discovery.



![DNS Resolution](screenshots/06-dns-resolution.png)



## 7. Network Connectivity Testing



Validated ICMP and TCP connectivity between the workstation and domain controller.



| Service | Protocol | Result |

|---|---|---|

| Network Connectivity | ICMP | Passed |

| DNS | TCP 53 | Passed |

| Kerberos | TCP 88 | Passed |

| LDAP | TCP 389 | Passed |

| SMB | TCP 445 | Passed |



TCP testing confirms port reachability rather than complete application functionality.



![Network Connectivity](screenshots/07-network-connectivity.png)



## Security Considerations



- Internal virtual networking

- Restricted virtual network adapter configuration

- No direct NAT or bridged connectivity on the four verified DC01 adapters

- IP addresses omitted from public documentation

- MAC addresses redacted

- Credentials and unique directory identifiers excluded

- Fictional lab environment separated from production infrastructure



## Technical Skills Demonstrated



- Windows Server administration

- Virtualization management

- Active Directory Domain Services

- DNS administration

- IPv4 network configuration

- Domain integration

- PowerShell administration

- Network troubleshooting

- Infrastructure documentation

- Security-conscious technical documentation



## Validation Summary



The domain controller and client workstation successfully communicate over the internal virtual network. Domain membership, secure channel integrity, DNS resolution, and core TCP service reachability were verified.





