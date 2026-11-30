# AA ONE HIS Threat Model v1.3

Status: working threat-treatment register. It is not a penetration test, security certification or privacy impact assessment.

## Protected assets and trust boundaries

Protected assets include patient identity and clinical records, credentials and sessions, medication and financial records, consent decisions, audit evidence, encryption/signing keys, backups and release-control evidence. Trust boundaries exist between the LAN client and API, API and PostgreSQL, primary and standby hosts, remote-support channel, backup storage, external code/master-data sources and each participating facility.

| Threat ID | Threat | Primary control in this baseline | Residual work before pilot |
|---|---|---|---|
| THR-001 | Credential stuffing and password guessing | Account lockout and database-backed login rate limit | Validate reverse-proxy IP handling, distributed limits, MFA and alerting. |
| THR-002 | Stolen session token | Hashed token storage, expiry, revocation and no-store responses | Secure cookie/client storage design, rotation and device risk review. |
| THR-003 | Privilege escalation | Database-backed active roles/permissions and MFA gates for privileged security actions | Independent authorization testing and privileged-access review. |
| THR-004 | Cross-facility disclosure | Composite facility keys and consent-scoped sharing | PostgreSQL integration, adversarial API and privacy review. |
| THR-005 | Emergency-access abuse | Short expiry, declared scope, reason, separate approver and audit/outbox evidence | Define true emergency workflow, retrospective review and alert delivery. |
| THR-006 | Audit theft or alteration | Separate export request/approval and encrypted-output completion rule | Append-only external archive, signing, retention and monitoring. |
| THR-007 | SQL injection or excessive database privilege | Parameterized queries and least-privilege role template | Execute grants on target, role tests and code review. |
| THR-008 | Malicious diagnostic attachment | Hash verification, quarantine and scanner-only release | Integrate and validate selected scanner/object store. |
| THR-009 | Remote-support compromise | Signed entitlement, separate approval, expiry and no shell execution | Secure channel, operator identity, session recording and incident drill. |
| THR-010 | Ransomware or destructive failure | Standby, encrypted independent backup and restore evidence | Immutable/offline copy and full target-host recovery drill. |
| THR-011 | Browser/API response attacks | Powered-by suppression, CSP, frame, MIME, referrer and cache headers | TLS/HSTS at approved reverse proxy and automated header scanning. |
| THR-012 | Insider misuse | Named users, purpose, permissions and evidence | Behavioral monitoring, periodic access review and sanctions process. |

Every open high or critical treatment must have an owner, due date, verification evidence and authorized risk decision before pilot approval.
