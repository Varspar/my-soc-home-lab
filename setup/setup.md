# Windows SOC Home Lab Setup Guide

This guide builds the lab on a Windows analyst workstation while keeping the same SOC stack: Splunk Enterprise, Splunk Universal Forwarder, Ubuntu Server, Kali Linux, Apache, SSH, Hydra, and Nmap.

## Prerequisites

- Windows 10 or Windows 11 host
- 16 GB RAM recommended
- 100 GB free disk space recommended
- Administrator access on Windows
- Splunk account for the free Splunk Enterprise download
- One virtualization option:
  - Hyper-V on Windows Pro, Enterprise, or Education
  - VirtualBox on Windows Home or systems where Hyper-V is unavailable

## Network Reference

Use a host-only or internal lab network so the attack traffic remains isolated from the home network.

| Machine | Role | IP |
|---------|------|----|
| Windows host | Analyst workstation and Splunk SIEM | 192.168.56.1 |
| Ubuntu Server | Victim endpoint | 192.168.56.21 |
| Kali Linux | Attacker machine | 192.168.56.14 |

## Phase 1 - Create the Windows Lab Network

### Option A - VirtualBox Host-Only Network

1. Open VirtualBox.
2. Go to `File > Tools > Network Manager`.
3. Create or edit a host-only adapter.
4. Set IPv4 address to `192.168.56.1`.
5. Set IPv4 network mask to `255.255.255.0`.
6. Disable DHCP if you want static addressing for clean documentation.

### Option B - Hyper-V Internal Switch

Run PowerShell as Administrator:

```powershell
New-VMSwitch -Name "SOC-Lab-Internal" -SwitchType Internal
New-NetIPAddress -IPAddress 192.168.56.1 -PrefixLength 24 -InterfaceAlias "vEthernet (SOC-Lab-Internal)"
```

If the interface already exists, confirm the address:

```powershell
Get-NetIPAddress -IPAddress 192.168.56.1
```

## Phase 2 - Install Splunk Enterprise on Windows

1. Download Splunk Enterprise for Windows from `https://www.splunk.com`.
2. Run the MSI installer as Administrator.
3. Install to the default path:

```text
C:\Program Files\Splunk
```

4. Start Splunk from Windows Services or PowerShell:

```powershell
Start-Service splunkd
```

5. Open Splunk Web:

```text
http://localhost:8000
```

6. Configure the receiving port:
   - Go to `Settings > Forwarding and receiving`.
   - Select `Configure receiving`.
   - Add port `9997`.

7. Allow the forwarder port through Windows Defender Firewall:

```powershell
New-NetFirewallRule -DisplayName "Splunk Universal Forwarder 9997" -Direction Inbound -Protocol TCP -LocalPort 9997 -Action Allow
```

## Phase 3 - Build the Ubuntu Victim VM

Install Ubuntu Server 22.04 LTS as a VM and attach it to the lab network.

Recommended VM sizing:

| Setting | Value |
|---------|-------|
| CPU | 2 cores |
| RAM | 4096 MB |
| Disk | 25 GB |
| Network | Host-only or internal lab network |

Set a static IP on Ubuntu:

```bash
sudo nano /etc/netplan/00-installer-config.yaml
```

Example netplan configuration:

```yaml
network:
  version: 2
  ethernets:
    enp0s3:
      addresses:
        - 192.168.56.21/24
      routes:
        - to: default
          via: 192.168.56.1
      nameservers:
        addresses:
          - 8.8.8.8
```

Apply the change:

```bash
sudo netplan apply
ip a
```

Install services used for telemetry and attack simulation:

```bash
sudo apt update
sudo apt upgrade -y
sudo apt install apache2 openssh-server net-tools -y
sudo systemctl enable apache2 ssh
sudo systemctl start apache2 ssh
```

## Phase 4 - Build the Kali Attacker VM

Install Kali Linux as a VM and attach it to the same lab network.

Recommended VM sizing:

| Setting | Value |
|---------|-------|
| CPU | 2 cores |
| RAM | 4096 MB |
| Disk | 30 GB |
| Network | Host-only or internal lab network |

Set Kali to `192.168.56.14` using the desktop network settings or `/etc/network/interfaces`.

Update Kali and prepare the wordlist:

```bash
sudo apt update
sudo apt upgrade -y
sudo gzip -d /usr/share/wordlists/rockyou.txt.gz
```

## Phase 5 - Verify Network Connectivity

From Kali:

```bash
ping -c 3 192.168.56.21
nmap -sn 192.168.56.0/24
```

From Ubuntu:

```bash
ping -c 3 192.168.56.1
```

From Windows PowerShell:

```powershell
Test-NetConnection 192.168.56.21 -Port 22
Test-NetConnection 192.168.56.21 -Port 80
```

## Phase 6 - Install Splunk Universal Forwarder on Ubuntu

Download the Linux x86_64 Universal Forwarder from Splunk:

```bash
wget -O splunkforwarder.tgz "https://download.splunk.com/products/universalforwarder/releases/10.2.3/linux/splunkforwarder-10.2.3-4d61cf8a5c0c-linux-amd64.tgz"
```

Install and start the forwarder:

```bash
sudo tar -xvzf splunkforwarder.tgz -C /opt
sudo /opt/splunkforwarder/bin/splunk start --accept-license
```

Point the forwarder to Splunk on Windows:

```bash
sudo /opt/splunkforwarder/bin/splunk add forward-server 192.168.56.1:9997 -auth admin:yourpassword
```

Add monitored log sources:

```bash
sudo /opt/splunkforwarder/bin/splunk add monitor /var/log/auth.log -auth admin:yourpassword
sudo /opt/splunkforwarder/bin/splunk add monitor /var/log/syslog -auth admin:yourpassword
sudo /opt/splunkforwarder/bin/splunk add monitor /var/log/apache2/access.log -auth admin:yourpassword
sudo /opt/splunkforwarder/bin/splunk add monitor /var/log/apache2/error.log -auth admin:yourpassword
```

Restart and enable boot start:

```bash
sudo /opt/splunkforwarder/bin/splunk restart
sudo /opt/splunkforwarder/bin/splunk enable boot-start
```

## Phase 7 - Validate Splunk Ingestion

In Splunk Web on Windows, run:

```spl
index=* host=* source="/var/log/auth.log"
| table _time host source _raw
```

Generate a test SSH event from Kali:

```bash
ssh wronguser@192.168.56.21
```

Then search:

```spl
index=* "Failed password"
| table _time host source _raw
```

If events appear within 30 seconds, the Windows-to-Linux log pipeline is working.

## Phase 8 - Controlled Attack Simulation

Run these only inside the isolated lab network.

SSH brute force simulation:

```bash
hydra -l user01 -P /usr/share/wordlists/rockyou.txt ssh://192.168.56.21 -t 4 -V
```

Nmap reconnaissance:

```bash
nmap -sn 192.168.56.0/24
nmap -sV 192.168.56.21
nmap -sV -sC -O 192.168.56.21
```

Privilege escalation and persistence simulation should only be performed with a test account created specifically for the lab.

## Phase 9 - Windows Analyst Checklist

- Splunk Web opens at `http://localhost:8000`.
- TCP port `9997` is listening on the Windows host.
- Ubuntu can reach `192.168.56.1:9997`.
- Splunk receives `/var/log/auth.log` events.
- Kali can reach Ubuntu on ports `22` and `80`.
- SPL searches identify attacker IP `192.168.56.14`.
- Incident reports include timeline, impact, MITRE mapping, and remediation.

