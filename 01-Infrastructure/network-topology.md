# Enterprise Network Topology

```mermaid
flowchart TB
    subgraph HOST["Physical Host Computer"]
        subgraph VB["Oracle VirtualBox"]
            DC["DC01 - Windows Server 2025"]
            CLIENT["CLIENT01 - Windows 11 Pro"]
            NET["EnterpriseLab - Internal Network"]

            DC --- NET
            CLIENT --- NET
        end
    end
```

## Network Design

- Active Directory domain: corp.lab
- Centralized authentication and authorization
- Internal DNS resolution
- Group Policy management
- Departmental file sharing
- VirtualBox internal networking

## Security Considerations

IP addresses, MAC addresses, credentials, and unique system identifiers are intentionally omitted from public documentation.
