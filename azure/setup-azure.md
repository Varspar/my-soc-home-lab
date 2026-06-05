# Azure SOC Home Lab Setup Guide

This guide builds a DetectionLab-inspired SOC environment in Azure using Microsoft Sentinel. It is personalized for Clifton Vaz and designed to complement the existing Windows/Splunk lab in this repository.

## Prerequisites

- Azure subscription with permission to create resource groups, virtual machines, networking, Log Analytics, and Microsoft Sentinel resources
- Azure CLI
- Terraform 1.5 or newer
- Your current public IP address
- A strong temporary lab password
- Budget alert configured in Azure Cost Management

Find your public IP:

```powershell
(Invoke-RestMethod -Uri "https://api.ipify.org") + "/32"
```

Sign in to Azure:

```powershell
az login
az account show --output table
```

## Lab Design

| System | Role | Private IP | Main Telemetry |
|--------|------|------------|----------------|
| Windows Server 2022 | Endpoint and analyst workflow testing | 10.56.10.10 | Security event logs |
| Ubuntu Server 22.04 | Linux victim and web server | 10.56.10.20 | Syslog, SSH, sudo, Apache service activity |
| Microsoft Sentinel | Cloud SIEM | N/A | KQL analytics, incidents, hunting |

Public management access is restricted to your own `/32` public IP through the Azure network security group.

## Phase 1 - Configure Terraform Variables

Copy the sample variable file:

```powershell
Copy-Item .\terraform.tfvars.example .\terraform.tfvars
```

Edit `terraform.tfvars`:

```hcl
project_name          = "clifton-soc"
location              = "northeurope"
admin_username        = "cliftonadmin"
admin_password        = "Use-A-Strong-Temporary-Password"
source_public_ip_cidr = "YOUR.PUBLIC.IP.ADDRESS/32"
```

Do not commit `terraform.tfvars` if it contains a real password.

## Phase 2 - Deploy Azure Infrastructure

From `azure/terraform`:

```powershell
terraform init
terraform fmt
terraform validate
terraform plan
terraform apply
```

Capture the outputs:

```powershell
terraform output
```

Record the Windows and Ubuntu public IPs in your private notes for testing and screenshots.

## Phase 3 - Confirm Sentinel Ingestion

Open the Azure portal:

1. Go to `Microsoft Sentinel`.
2. Open the workspace named `law-clifton-soc`.
3. Go to `Logs`.
4. Run the validation queries below.

Windows event validation:

```kql
SecurityEvent
| take 10
```

Linux syslog validation:

```kql
Syslog
| take 10
```

If events do not appear immediately, wait 5 to 15 minutes for Azure Monitor Agent provisioning and data collection rule association.

## Phase 4 - Generate Controlled Telemetry

Run only against systems you own inside this lab.

Linux SSH failed login test:

```powershell
ssh wronguser@<ubuntu-public-ip>
```

Linux web request test:

```powershell
Invoke-WebRequest -Uri "http://<ubuntu-public-ip>"
```

Windows failed logon test:

1. RDP to the Windows public IP.
2. Attempt one failed sign-in using a test username.
3. Sign in with the correct lab administrator account.

Optional Linux command activity after SSH login:

```bash
sudo whoami
sudo useradd lab-backup-test
sudo passwd -l lab-backup-test
```

## Phase 5 - Hunt and Build Incidents

Use the detections in `../sentinel/kql-detections.md`.

Recommended screenshots:

- Azure resource group overview
- Microsoft Sentinel workspace overview
- Log Analytics query results for `SecurityEvent`
- Log Analytics query results for `Syslog`
- Failed logon detection results
- Incident timeline or hunting query output

## Phase 6 - Cleanup

Destroy the lab when the evidence is collected:

```powershell
terraform destroy
```

Confirm the resource group is gone:

```powershell
az group list --query "[?name=='rg-clifton-soc-lab']" --output table
```

## Analyst Checklist

- Azure resources are tagged with Clifton's portfolio metadata.
- RDP and SSH are restricted to a trusted `/32` public IP.
- Sentinel is enabled on the Log Analytics workspace.
- Windows Security events are searchable in `SecurityEvent`.
- Linux authentication events are searchable in `Syslog`.
- KQL detections return controlled lab evidence.
- Final reports include timeline, affected assets, MITRE ATT&CK mapping, and remediation.
