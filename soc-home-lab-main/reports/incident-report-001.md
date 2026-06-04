# Incident Report 001 - SSH Brute Force Attack

## Incident Summary

| Field | Detail |
|-------|--------|
| Date | 2026-05-14 |
| Time | 16:32 UTC |
| Severity | High |
| Type | SSH Brute Force |
| Status | Detected and contained in lab |
| Analyst | Clifton Vaz |
| Environment | Windows-hosted Splunk SOC lab |

## Executive Summary

Kali Linux generated a controlled SSH brute force attack against the Ubuntu victim server. Splunk received the authentication logs through Universal Forwarder and identified a high-volume pattern of failed password attempts from a single source IP. No successful authentication was observed during this scenario.

## Timeline

| Time | Event |
|------|-------|
| 16:32:42 | Hydra brute force initiated from Kali `192.168.56.14` |
| 16:32:46 | First failed login recorded in `/var/log/auth.log` |
| 16:32:46 | Universal Forwarder shipped the event to Windows Splunk host |
| 16:32:47 | Splunk indexed the authentication event |
| 16:33:00 | Analyst identified the failed-login burst with SPL |
| 16:33:10 | Attacker source confirmed as `192.168.56.14` |

## Attack Details

| Item | Detail |
|------|--------|
| Attacker | Kali Linux VM |
| Attacker IP | `192.168.56.14` |
| Target | Ubuntu Server VM |
| Target IP | `192.168.56.21` |
| Target service | SSH on TCP/22 |
| Tool | Hydra |
| Wordlist | `rockyou.txt` |
| Threads | 4 |
| Username tested | `user01` |

## Detection Method

```spl
index=* source="/var/log/auth.log" "Failed password"
| rex "from (?<src_ip>\d+\.\d+\.\d+\.\d+)"
| stats count min(_time) as first_seen max(_time) as last_seen by src_ip
| where count >= 10
| convert ctime(first_seen) ctime(last_seen)
| sort - count
```

## Evidence

- Multiple failed SSH authentication attempts were recorded in `/var/log/auth.log`.
- All attempts originated from `192.168.56.14`.
- Event volume and timing matched automated brute force behavior.
- Logs were available in Splunk within seconds of generation.

## Impact Assessment

| Area | Impact |
|------|--------|
| Confidentiality | No confirmed data exposure |
| Integrity | No file or account changes observed |
| Availability | Low risk during the controlled test |
| Account compromise | No successful login detected |

## MITRE ATT&CK Mapping

| Technique | ID | Relevance |
|-----------|----|-----------|
| Brute Force | T1110 | Password guessing against SSH |
| Password Guessing | T1110.001 | Single-user credential guessing |
| Remote Services | T1021 | SSH exposed as remote access path |

## Recommendations

1. Disable password authentication and require SSH keys.
2. Deploy fail2ban or equivalent lockout controls.
3. Alert when failed SSH logins exceed 10 events in 1 minute.
4. Restrict SSH access to approved management IPs.
5. Review authentication logs daily for repeated source IPs.

## Lessons Learned

- Brute force activity produces clear authentication telemetry.
- Splunk Universal Forwarder provided near-real-time visibility.
- Regex extraction in SPL quickly isolated the attacker IP.
- Detection thresholds should be tuned to distinguish mistakes from attacks.

