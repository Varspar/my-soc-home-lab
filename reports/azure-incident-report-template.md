# Azure Incident Report Template

## Incident Summary

| Field | Detail |
|-------|--------|
| Date | YYYY-MM-DD |
| Time | HH:MM UTC |
| Severity | Low / Medium / High |
| Type | Example: SSH brute force, Windows failed logon, privilege activity |
| Status | Detected and contained in lab |
| Analyst | Clifton Vaz |
| Environment | Azure SOC Home Lab with Microsoft Sentinel |

## Executive Summary

Summarize what happened, which Azure lab assets were involved, how Microsoft Sentinel detected the activity, and the final analyst conclusion.

## Affected Assets

| Asset | Role | IP / Identifier | Evidence Source |
|-------|------|-----------------|-----------------|
| win-endpoint | Windows endpoint | 10.56.10.10 | SecurityEvent |
| ubuntu-web | Linux web server | 10.56.10.20 | Syslog |

## Timeline

| Time | Event |
|------|-------|
| HH:MM:SS | Controlled activity began |
| HH:MM:SS | First event appeared in Sentinel |
| HH:MM:SS | Detection query identified suspicious pattern |
| HH:MM:SS | Analyst confirmed scope and impact |

## Detection Method

```kql
Paste the KQL query used for detection.
```

## Evidence

- Sentinel table queried:
- Number of matching events:
- Source account or IP:
- Target host:
- Screenshot reference:

## MITRE ATT&CK Mapping

| Technique | ID | Relevance |
|-----------|----|-----------|
| Brute Force | T1110 | Repeated authentication attempts |
| Valid Accounts | T1078 | Successful access after authentication |
| Account Discovery | T1087 | Optional account enumeration evidence |

## Impact Assessment

| Area | Impact |
|------|--------|
| Confidentiality | Lab-only assessment |
| Integrity | Lab-only assessment |
| Availability | Lab-only assessment |
| Account compromise | Confirmed / not confirmed |

## Recommendations

1. Restrict management access to approved IPs.
2. Require MFA for interactive user access.
3. Use Just-in-Time VM access where available.
4. Alert on repeated failed authentication.
5. Review privileged command and account creation activity.

## Lessons Learned

Document what the lab proved about Azure telemetry, Sentinel detections, KQL tuning, and incident response workflow.
