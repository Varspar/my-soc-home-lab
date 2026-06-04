# Incident Report 002 - Nmap Reconnaissance Attack

## Incident Summary

| Field | Detail |
|-------|--------|
| Date | 2026-05-21 |
| Time | 16:38 IST |
| Severity | High |
| Type | Network reconnaissance and service discovery |
| Attacker IP | `192.168.56.14` |
| Victim IP | `192.168.56.21` |
| Status | Detected and analyzed |
| Analyst | Clifton Vaz |
| Environment | Windows-hosted Splunk SOC lab |

## Executive Summary

Kali Linux performed a staged Nmap reconnaissance scan against the Ubuntu victim server. Splunk captured authentication and service-probing artifacts that showed host discovery, SSH version probing, script-based checks, and exposed service enumeration. The most important security finding was an exposed Elasticsearch service on TCP/9200.

## Attack Stages

### Stage 1 - Host Discovery

```bash
nmap -sn 192.168.56.0/24
```

Purpose: identify live systems on the isolated lab subnet.

### Stage 2 - Service Version Scan

```bash
nmap -sV 192.168.56.21
```

Purpose: enumerate open ports and service versions on Ubuntu.

### Stage 3 - Default Script and OS Scan

```bash
nmap -sV -sC -O 192.168.56.21
```

Purpose: run NSE default scripts and attempt operating system fingerprinting.

## Open Ports Discovered

| Port | Service | Observed Version | Risk |
|------|---------|------------------|------|
| 22/tcp | SSH | OpenSSH | Medium |
| 80/tcp | HTTP | Apache 2.4.x | Medium |
| 9200/tcp | Elasticsearch | 7.x style response | Critical |

## Critical Finding - Elasticsearch on Port 9200

Elasticsearch was exposed to the lab network on TCP/9200. In a real environment, an unauthenticated Elasticsearch interface can expose index metadata, sensitive records, and destructive API methods. This would be treated as a critical misconfiguration because attackers routinely scan for exposed Elasticsearch nodes.

## Evidence Detected in Splunk

### Search 1 - SSH Banner Exchange Failures

```spl
index=* source="/var/log/auth.log" "banner exchange"
| table _time host source _raw
```

Finding: multiple SSH banner-related events from `192.168.56.14`, consistent with Nmap service detection.

### Search 2 - Key Exchange Failures

```spl
index=* source="/var/log/auth.log" "Unable to negotiate"
| table _time host source _raw
```

Finding: failed SSH negotiation events consistent with automated scanner behavior.

### Search 3 - Attacker Event Count

```spl
index=* "192.168.56.14"
| stats count by host source
| sort - count
```

Finding: attacker activity was visible across multiple log sources.

### Search 4 - Reconnaissance Timeline

```spl
index=* "192.168.56.14"
| timechart span=1m count
```

Finding: scan activity clustered around the Nmap execution window.

## Impact Assessment

| Area | Impact |
|------|--------|
| Confidentiality | High - services and versions exposed |
| Integrity | No modification observed |
| Availability | No denial of service observed |
| Follow-on risk | High - exposed service data could support exploitation |

## MITRE ATT&CK Mapping

| Technique | ID | Description |
|-----------|----|-------------|
| Active Scanning | T1595 | Nmap host and service scans |
| Network Service Discovery | T1046 | Port and service version detection |
| System Information Discovery | T1082 | OS fingerprinting attempt |

## Recommendations

1. Bind Elasticsearch to localhost or an approved management subnet only.
2. Require authentication and TLS for Elasticsearch.
3. Restrict SSH access with host firewall rules.
4. Remove default Apache content and harden exposed web services.
5. Alert on repeated SSH negotiation failures from the same source.
6. Add IDS coverage for port scan detection if the lab is expanded.

## Lessons Learned

- Nmap reconnaissance can be detected indirectly through service logs.
- SSH banner and key exchange messages are useful scanner indicators.
- Exposed data services should be treated as high-risk even in small labs.
- Splunk timelines help separate a single scan from ongoing background noise.

