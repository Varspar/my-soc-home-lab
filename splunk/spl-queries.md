# SPL Detection Queries

These searches were written for a Windows-hosted Splunk lab receiving Linux telemetry from Ubuntu through Splunk Universal Forwarder.

## Lab Constants

| Entity | IP |
|--------|----|
| Windows Splunk host | 192.168.56.1 |
| Kali attacker | 192.168.56.14 |
| Ubuntu victim | 192.168.56.21 |

## 1. SSH Brute Force - Failed Password Burst

Counts failed SSH logins by source IP and highlights high-volume sources.

```spl
index=* source="/var/log/auth.log" "Failed password"
| rex "from (?<src_ip>\d+\.\d+\.\d+\.\d+)"
| stats count min(_time) as first_seen max(_time) as last_seen by src_ip
| where count >= 10
| convert ctime(first_seen) ctime(last_seen)
| sort - count
```

## 2. SSH Brute Force Timeline

Shows failed SSH attempts over time for quick dashboarding.

```spl
index=* source="/var/log/auth.log" "Failed password"
| timechart span=1m count as failed_ssh_attempts
```

## 3. Successful SSH Login From Attacker

Finds successful SSH authentication from the Kali VM.

```spl
index=* source="/var/log/auth.log" "Accepted password" "192.168.56.14"
| rex "Accepted password for (?<user>\S+) from (?<src_ip>\d+\.\d+\.\d+\.\d+)"
| table _time host user src_ip source _raw
| sort _time
```

## 4. Nmap Reconnaissance - SSH Banner and Key Exchange Noise

Detects common SSH log artifacts created during version scans and NSE script probing.

```spl
index=* source="/var/log/auth.log" ("banner exchange" OR "Unable to negotiate" OR "kex_exchange_identification")
| rex "from (?<src_ip>\d+\.\d+\.\d+\.\d+)"
| stats count values(_raw) as sample_events by src_ip host
| sort - count
```

## 5. Apache Reconnaissance Events

Reviews Apache traffic from the attacker IP.

```spl
index=* source="/var/log/apache2/access.log" "192.168.56.14"
| table _time host source _raw
| sort _time
```

## 6. Sudo Privilege Escalation Activity

Finds sudo sessions and command execution that may indicate privilege escalation.

```spl
index=* source="/var/log/auth.log" "sudo"
| rex "sudo:\s+(?<user>\S+)\s+:"
| table _time host user source _raw
| sort _time
```

## 7. Root Shell Session Detection

Looks for session creation tied to root access.

```spl
index=* source="/var/log/auth.log" ("session opened for user root" OR "sudo su")
| table _time host source _raw
| sort _time
```

## 8. Linux Account Creation

Detects account creation events associated with persistence.

```spl
index=* source="/var/log/auth.log" ("useradd" OR "new user" OR "new group")
| table _time host source _raw
| sort _time
```

## 9. Full Attacker Timeline

Correlates all events linked to the Kali attacker IP.

```spl
index=* "192.168.56.14"
| table _time host source sourcetype _raw
| sort _time
```

## 10. High Volume Source IPs

Finds source IPs producing unusual event volume.

```spl
index=*
| rex "from (?<src_ip>\d+\.\d+\.\d+\.\d+)"
| stats count by src_ip
| where isnotnull(src_ip) AND count > 50
| sort - count
```

