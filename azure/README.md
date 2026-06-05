# Azure SOC Home Lab - Microsoft Sentinel

This folder contains Clifton Vaz's Azure version of the SOC home lab. It is inspired by DetectionLab's cloud deployment model, but simplified and personalized for a Microsoft-focused analyst portfolio.

## Lab Purpose

Build a small Azure environment that can generate, collect, and investigate security telemetry in Microsoft Sentinel. The lab shows cloud SOC fundamentals: Azure resource design, secure network exposure, endpoint telemetry collection, KQL detection logic, incident triage, and cost-aware cleanup.

## Architecture

```mermaid
flowchart LR
    Analyst["Clifton's Windows Workstation<br/>Trusted public IP only"] -->|"RDP / SSH / HTTP testing"| AzureNSG["Azure NSG<br/>CIDR allow-listed access"]
    AzureNSG --> WinEndpoint["Windows Server Endpoint<br/>10.56.10.10"]
    AzureNSG --> Ubuntu["Ubuntu Web Server<br/>10.56.10.20"]
    WinEndpoint -->|"Windows Security events<br/>Azure Monitor Agent"| LAW["Log Analytics Workspace"]
    Ubuntu -->|"Syslog auth/authpriv/daemon<br/>Azure Monitor Agent"| LAW
    LAW --> Sentinel["Microsoft Sentinel<br/>KQL detections and incidents"]
    Sentinel --> Reports["Portfolio Reports<br/>MITRE mapping, findings, recommendations"]
```

## Azure Components

| Component | Purpose |
|-----------|---------|
| Resource group | Keeps the lab easy to find, tag, and delete |
| Virtual network | Isolated private network for lab systems |
| Network security group | Restricts RDP, SSH, and HTTP to Clifton's trusted public IP |
| Windows Server VM | Windows endpoint telemetry and analyst workflow testing |
| Ubuntu Server VM | Linux authentication, syslog, SSH, and Apache telemetry |
| Log Analytics workspace | Central log store |
| Microsoft Sentinel | SIEM analytics, investigation, and incident workflow |
| Azure Monitor Agent | Sends Windows Event Logs and Linux syslog to the workspace |

## Detection Scenarios

| Scenario | Data Source | Detection File |
|----------|-------------|----------------|
| Windows failed logon burst | `SecurityEvent` | `../sentinel/kql-detections.md` |
| Windows successful logon after failures | `SecurityEvent` | `../sentinel/kql-detections.md` |
| Linux SSH brute force | `Syslog` | `../sentinel/kql-detections.md` |
| Linux sudo/root activity | `Syslog` | `../sentinel/kql-detections.md` |
| Web reconnaissance against Apache | `Syslog` plus HTTP access testing | `../sentinel/kql-detections.md` |

## Build

Start with [setup-azure.md](setup-azure.md), then deploy the Terraform in [terraform](terraform/).

Keep the lab short-lived. Deploy it, generate telemetry, take screenshots, write reports, and destroy the resource group when finished.
