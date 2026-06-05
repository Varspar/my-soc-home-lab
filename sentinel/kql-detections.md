# Microsoft Sentinel KQL Detection Queries

These KQL searches support Clifton Vaz's Azure SOC Home Lab. They are written for Microsoft Sentinel with Windows Security events and Linux syslog collected through Azure Monitor Agent.

## Lab Constants

| Entity | Value |
|--------|-------|
| Windows endpoint | `win-endpoint` / `10.56.10.10` |
| Ubuntu server | `ubuntu-web` / `10.56.10.20` |
| Workspace | `law-clifton-soc` |
| Analyst | Clifton Vaz |

## 1. Windows Failed Logon Burst

Detects high-volume failed Windows logons.

```kql
SecurityEvent
| where EventID == 4625
| summarize failed_logons=count(), first_seen=min(TimeGenerated), last_seen=max(TimeGenerated) by Account, IpAddress, Computer
| where failed_logons >= 5
| order by failed_logons desc
```

## 2. Successful Windows Logon After Failures

Finds a successful logon from the same account or IP after failed attempts.

```kql
let FailedLogons =
    SecurityEvent
    | where EventID == 4625
    | project failed_time=TimeGenerated, Account, IpAddress, Computer;
SecurityEvent
| where EventID == 4624
| project success_time=TimeGenerated, Account, IpAddress, Computer, LogonType
| join kind=inner FailedLogons on Account, IpAddress, Computer
| where success_time between (failed_time .. failed_time + 30m)
| summarize failures_before_success=count(), first_failed=min(failed_time), first_success=min(success_time) by Account, IpAddress, Computer, LogonType
| order by failures_before_success desc
```

## 3. Linux SSH Failed Password Burst

Detects repeated failed SSH authentication in Linux syslog.

```kql
Syslog
| where Facility in ("auth", "authpriv")
| where SyslogMessage has "Failed password"
| parse SyslogMessage with * "from " src_ip " port" *
| summarize failed_ssh=count(), first_seen=min(TimeGenerated), last_seen=max(TimeGenerated) by HostName, src_ip
| where failed_ssh >= 5
| order by failed_ssh desc
```

## 4. Linux Successful SSH Login

Shows successful SSH authentication events.

```kql
Syslog
| where Facility in ("auth", "authpriv")
| where SyslogMessage has "Accepted password" or SyslogMessage has "Accepted publickey"
| parse SyslogMessage with * "for " user " from " src_ip " port" *
| project TimeGenerated, HostName, user, src_ip, SyslogMessage
| order by TimeGenerated asc
```

## 5. Linux Sudo and Root Session Activity

Identifies privileged command execution and root session activity.

```kql
Syslog
| where Facility in ("auth", "authpriv")
| where SyslogMessage has_any ("sudo:", "session opened for user root", "COMMAND=")
| project TimeGenerated, HostName, ProcessName, SyslogMessage
| order by TimeGenerated asc
```

## 6. Linux Account Creation

Detects account creation or group modification activity.

```kql
Syslog
| where Facility in ("auth", "authpriv")
| where SyslogMessage has_any ("useradd", "new user", "new group", "adduser")
| project TimeGenerated, HostName, ProcessName, SyslogMessage
| order by TimeGenerated asc
```

## 7. Windows Local Account Changes

Finds local user and group management activity.

```kql
SecurityEvent
| where EventID in (4720, 4722, 4723, 4724, 4725, 4726, 4732, 4733)
| project TimeGenerated, Computer, EventID, Activity, TargetAccount, SubjectAccount
| order by TimeGenerated asc
```

## 8. High-Value Windows Security Events

Quick triage view for events often used during endpoint investigation.

```kql
SecurityEvent
| where EventID in (4624, 4625, 4672, 4688, 4720, 4732, 1102)
| summarize count() by EventID, Activity, Computer
| order by count_ desc
```

## 9. Linux Full Authentication Timeline

Creates a compact timeline for SSH, sudo, and account activity.

```kql
Syslog
| where Facility in ("auth", "authpriv")
| where SyslogMessage has_any ("Failed password", "Accepted password", "Accepted publickey", "sudo", "useradd", "session opened")
| project TimeGenerated, HostName, ProcessName, SyslogMessage
| order by TimeGenerated asc
```

## 10. Cost and Noise Review

Checks which tables are producing the most data.

```kql
Usage
| where TimeGenerated > ago(24h)
| summarize total_mb=sum(Quantity) by DataType
| order by total_mb desc
```
