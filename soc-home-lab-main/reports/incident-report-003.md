# Incident Report 003 - Privilege Escalation and Persistence

## Incident Summary

| Field | Detail |
|-------|--------|
| Date | 2026-05-26 |
| Time | 07:36 UTC |
| Severity | Critical |
| Type | Privilege escalation and persistence |
| Attacker IP | `192.168.56.14` |
| Victim IP | `192.168.56.21` |
| Compromised Account | `user01` |
| Backdoor Account | `hacker` |
| Status | Detected and analyzed |
| Analyst | Clifton Vaz |
| Environment | Windows-hosted Splunk SOC lab |

## Executive Summary

The attacker gained SSH access to the Ubuntu victim as a standard user, identified unrestricted sudo permissions, escalated to root, performed local reconnaissance, and created a backdoor user account for persistence. Splunk captured the authentication, sudo, and account creation evidence required to reconstruct the full chain.

## Attack Chain

### Step 1 - Initial Access Through SSH

The attacker authenticated from Kali Linux to Ubuntu over SSH. A failed attempt preceded a successful login, creating a useful signal in `/var/log/auth.log`.

### Step 2 - Sudo Permission Review

```bash
sudo -l
```

Result:

```text
(ALL : ALL) ALL
```

This configuration gives the account the ability to execute any command as root.

### Step 3 - Root Escalation

```bash
sudo su
```

The attacker opened a root shell, increasing the incident severity from account compromise to full system compromise.

### Step 4 - Local Reconnaissance

```bash
cat /etc/passwd
netstat -tulnp
```

Observed services included SSH, Apache, and additional local services that could support further exploitation.

### Step 5 - Persistence Through Backdoor Account

```bash
useradd -m hacker
echo "hacker:hacker123" | chpasswd
```

The attacker created a new local account to maintain access after the original misconfiguration was remediated.

## Timeline

| Time UTC | Event |
|----------|-------|
| 07:36:22 | Authentication failure from `192.168.56.14` |
| 07:36:25 | Failed password for `user01` from `192.168.56.14` |
| 07:36:50 | Accepted password for `user01` from `192.168.56.14` |
| 07:38:14 | Sudo session opened for root |
| 07:42:05 | New user `hacker` created |

## Evidence Detected in Splunk

### Search 1 - Successful SSH Login

```spl
index=* source="/var/log/auth.log" "Accepted password" "192.168.56.14"
| table _time host source _raw
```

Finding: successful login from the Kali attacker VM.

### Search 2 - Sudo Escalation

```spl
index=* source="/var/log/auth.log" "sudo"
| table _time host source _raw
| sort _time
```

Finding: sudo activity showed root session creation by `user01`.

### Search 3 - Backdoor User Creation

```spl
index=* source="/var/log/auth.log" ("useradd" OR "new user" OR "new group")
| table _time host source _raw
```

Finding: local account `hacker` was created after the SSH login.

### Search 4 - Full Attack Timeline

```spl
index=* ("192.168.56.14" OR "new user" OR "sudo")
| table _time host source _raw
| sort _time
```

Finding: Splunk correlated the complete path from login to root activity to persistence.

## Impact Assessment

| Area | Impact |
|------|--------|
| Confidentiality | Critical - root access exposes all local data |
| Integrity | Critical - attacker created a persistent account |
| Availability | High - root can stop services or damage the host |
| Persistence | Critical - backdoor account survives reboot |

## MITRE ATT&CK Mapping

| Technique | ID | Description |
|-----------|----|-------------|
| Valid Accounts | T1078 | SSH login using valid credentials |
| Sudo and Sudo Caching | T1548.003 | Root escalation through sudo |
| Create Account: Local Account | T1136.001 | Backdoor user creation |
| Account Discovery | T1087 | `/etc/passwd` review |
| Network Service Discovery | T1046 | Listening service enumeration |

## Recommendations

1. Remove unrestricted sudo from `user01`.
2. Delete the `hacker` account and review all local users.
3. Require SSH key authentication and disable password login.
4. Alert on new Linux account creation events.
5. Alert on root shell creation through sudo.
6. Review `/etc/sudoers` and `/etc/sudoers.d/` regularly.
7. Forward authentication logs continuously and verify forwarder boot start.

## Cleanup Steps

Remove the backdoor account:

```bash
sudo userdel -r hacker
```

Review sudo permissions:

```bash
sudo visudo
sudo ls -la /etc/sudoers.d/
```

## Lessons Learned

- Unrestricted sudo access is effectively root access.
- Account creation events are high-value persistence indicators.
- A short attack chain can produce enough telemetry for a complete investigation.
- Windows-hosted Splunk can effectively centralize Linux endpoint evidence.

