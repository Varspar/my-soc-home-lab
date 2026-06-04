# Windows SOC Home Lab - Splunk SIEM Threat Detection

Portfolio SOC lab by Clifton Vaz, Microsoft Cybersecurity graduate.

This project demonstrates a Windows-hosted security operations lab using Splunk Enterprise, Ubuntu Server, Kali Linux, and realistic attacker tradecraft. The goal is to show end-to-end SOC analyst capability: lab design, log onboarding, adversary simulation, SPL detection engineering, investigation notes, MITRE ATT&CK mapping, and incident reporting.

## Executive Summary

I rebuilt this lab around a Windows analyst workstation to match a Microsoft-focused cybersecurity environment while keeping the original detection stack intact. Splunk runs on the Windows host, Ubuntu acts as the monitored victim endpoint, and Kali Linux generates controlled attack traffic. Logs are shipped from Ubuntu to Splunk Universal Forwarder and investigated through SPL.

## Architecture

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

## Technology Stack

- Splunk Enterprise on Windows
- Splunk Universal Forwarder on Ubuntu Server
- Ubuntu Server 22.04 LTS
- Kali Linux
- Apache2
- OpenSSH Server
- Hydra
- Nmap
- Hyper-V or VirtualBox networking on Windows

## Log Sources

| Log Source | Security Value |
|------------|----------------|
| `/var/log/auth.log` | SSH authentication, sudo usage, user creation, privilege escalation |
| `/var/log/syslog` | Linux system activity and service messages |
| `/var/log/apache2/access.log` | Web requests and potential reconnaissance |
| `/var/log/apache2/error.log` | Apache errors and failed web requests |

## Detection Coverage

| Scenario | Tooling | Detection Outcome |
|----------|---------|-------------------|
| SSH brute force | Hydra against OpenSSH | Failed login bursts detected and source IP extracted |
| Network reconnaissance | Nmap host discovery and service scans | Banner exchange and service probing events identified |
| Privilege escalation | Misconfigured sudo access | Sudo activity and root session evidence captured |
| Persistence | Backdoor Linux account creation | New user creation detected in Splunk |

## Investigation Artifacts

- [Setup guide](setup/setup.md)
- [SPL detection queries](splunk/spl-queries.md)
- [Incident 001 - SSH brute force](reports/incident-report-001.md)
- [Incident 002 - Nmap reconnaissance](reports/incident-report-002.md)
- [Incident 003 - Privilege escalation and persistence](reports/incident-report-003.md)
- [Screenshots](screenshots/)

## Skills Demonstrated

- Windows-based SOC lab design
- Splunk Enterprise configuration and log ingestion
- Splunk Universal Forwarder deployment on Linux
- SPL search, field extraction, and detection logic
- Linux authentication and service log analysis
- Threat simulation with Kali Linux, Hydra, and Nmap
- MITRE ATT&CK mapping
- Incident timeline reconstruction
- Security recommendations and remediation planning
- Clear technical documentation for portfolio review

## Key Analyst Takeaways

This lab shows how a SOC analyst can move from raw Linux telemetry to structured security findings. Each scenario includes attacker behavior, log evidence, SPL logic, impact assessment, and recommended controls. The Windows-hosted design also reflects the kind of Microsoft-centered workstation setup commonly used in enterprise security teams.

