# Clifton Vaz SOC Home Lab Portfolio

Portfolio SOC lab by Clifton Vaz, Microsoft Cybersecurity graduate.

This repository demonstrates a staged SOC analyst lab journey: first with a Windows-hosted Splunk environment, then with a DetectionLab-inspired Azure build using Microsoft Sentinel. The goal is to show practical capability across lab design, secure cloud deployment, log onboarding, adversary simulation, SPL and KQL detection engineering, incident investigation, MITRE ATT&CK mapping, and portfolio-quality reporting.

## Executive Summary

I rebuilt the original lab around a Windows analyst workstation to match a Microsoft-focused cybersecurity environment while keeping the core detection workflow intact. The local lab uses Splunk Enterprise on Windows, Ubuntu as a monitored victim endpoint, and Kali Linux for controlled attack traffic.

I then extended the same analyst workflow into Azure. The Azure version uses Terraform, Microsoft Sentinel, Log Analytics, Azure Monitor Agent, a Windows Server endpoint, and an Ubuntu telemetry source. This creates a more cloud-relevant SOC lab that reflects Microsoft security operations tooling while staying small enough to deploy, document, and destroy safely.

## Lab Tracks

| Track | Platform | SIEM | Purpose |
|-------|----------|------|---------|
| Local SOC lab | Windows, Ubuntu, Kali | Splunk Enterprise | Learn core ingestion, SPL detection, and incident reporting |
| Azure SOC lab | Azure VMs and Sentinel | Microsoft Sentinel | Demonstrate cloud SOC, KQL, Azure telemetry, and secure deployment |

## Local Splunk Architecture

```mermaid
flowchart LR
    Kali["Kali Linux Attacker VM<br/>192.168.56.14"] -->|"Hydra, Nmap, SSH activity"| Ubuntu["Ubuntu Server Victim VM<br/>192.168.56.21"]
    Ubuntu -->|"Splunk Universal Forwarder<br/>TCP 9997"| Windows["Windows 11 Analyst Host<br/>Splunk Enterprise<br/>192.168.56.1"]
    Windows -->|"SPL searches, dashboards, reports"| Findings["SOC Findings<br/>Detections, timelines, recommendations"]
```

| System | Role | IP Address | Purpose |
|--------|------|------------|---------|
| Windows 11 host | Analyst workstation and Splunk SIEM | 192.168.56.1 | Search, dashboarding, alert logic, reporting |
| Ubuntu Server 22.04 | Victim endpoint | 192.168.56.21 | SSH, Apache, Linux auth and system logs |
| Kali Linux | Attacker machine | 192.168.56.14 | Hydra brute force, Nmap reconnaissance, simulated intrusion |

## Azure Sentinel Architecture

```mermaid
flowchart LR
    Home["Clifton's trusted public IP"] -->|"RDP, SSH, HTTP testing"| NSG["Azure NSG<br/>allow-listed access"]
    NSG --> WinEndpoint["Windows Server Endpoint<br/>10.56.10.10"]
    NSG --> UbuntuAzure["Ubuntu Web Server<br/>10.56.10.20"]
    WinEndpoint -->|"SecurityEvent<br/>Azure Monitor Agent"| LAW["Log Analytics Workspace"]
    UbuntuAzure -->|"Syslog<br/>Azure Monitor Agent"| LAW
    LAW --> Sentinel["Microsoft Sentinel<br/>KQL detections"]
    Sentinel --> AzureReports["Azure Incident Reports"]
```

| Azure Component | Purpose |
|-----------------|---------|
| Terraform | Repeatable deployment and cleanup |
| Microsoft Sentinel | Cloud SIEM, hunting, analytics, incident workflow |
| Log Analytics | Central log store |
| Azure Monitor Agent | Windows Event Log and Linux syslog collection |
| Windows Server VM | Endpoint telemetry and Windows authentication scenarios |
| Ubuntu Server VM | SSH, sudo, syslog, and web service scenarios |

## Detection Coverage

| Scenario | Local Splunk | Azure Sentinel |
|----------|--------------|----------------|
| SSH brute force | SPL over `/var/log/auth.log` | KQL over `Syslog` |
| Network reconnaissance | SPL over SSH and Apache logs | KQL hunting plus HTTP/SSH telemetry |
| Privilege escalation | SPL over sudo/root session logs | KQL over Linux auth syslog |
| Persistence | SPL over Linux user creation logs | KQL over Linux and Windows account events |
| Windows failed logons | Optional local extension | KQL over `SecurityEvent` |

## Investigation Artifacts

- [Local setup guide](setup/setup.md)
- [Splunk SPL detection queries](splunk/spl-queries.md)
- [Azure SOC lab guide](azure/setup-azure.md)
- [Azure Terraform scaffold](azure/terraform/)
- [Microsoft Sentinel KQL detections](sentinel/kql-detections.md)
- [Incident 001 - SSH brute force](reports/incident-report-001.md)
- [Incident 002 - Nmap reconnaissance](reports/incident-report-002.md)
- [Incident 003 - Privilege escalation and persistence](reports/incident-report-003.md)
- [Azure incident report template](reports/azure-incident-report-template.md)
- [Screenshots](screenshots/)

## Skills Demonstrated

- Windows-based SOC lab design
- Azure SOC lab design with Microsoft Sentinel
- Terraform-based cloud deployment
- Secure network access using CIDR allow-listing
- Splunk Enterprise configuration and Linux log ingestion
- Azure Monitor Agent and Log Analytics onboarding
- SPL and KQL detection engineering
- Linux and Windows authentication analysis
- Threat simulation with Kali Linux, Hydra, Nmap, SSH, and controlled account activity
- MITRE ATT&CK mapping
- Incident timeline reconstruction
- Security recommendations and remediation planning
- Clear technical documentation for portfolio review

## Key Analyst Takeaways

This lab shows how a SOC analyst can move from raw endpoint telemetry to structured security findings across both traditional SIEM and Microsoft cloud SIEM workflows. The local Splunk track proves the fundamentals; the Azure Sentinel track personalizes the DetectionLab idea into a modern Microsoft security operations environment that can be deployed, investigated, screenshotted, reported, and destroyed cleanly.
