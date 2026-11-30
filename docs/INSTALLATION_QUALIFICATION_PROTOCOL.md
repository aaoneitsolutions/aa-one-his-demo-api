# Installation Qualification Protocol v1.0

Status: proposed protocol requiring execution on approved pilot hardware. It is not evidence that installation qualification has occurred.

## Controls

- Use synthetic identities and clinical scenarios only; real patient data is prohibited.
- Record installer and independent reviewer. They must be different people.
- Verify the signed release before installation and retain the verifier output.
- Execute each requirement below and attach objective evidence. A written assertion alone is insufficient.
- Record every variance as a deviation. Critical or high open deviations block readiness.

| Requirement ID | Qualification requirement | Traceable acceptance criterion |
|---|---|---|
| IQ-REL-001 | Release authenticity | Ed25519 signature and every manifest hash verify before extraction or execution. |
| IQ-HOST-001 | Approved host baseline | CPU, memory, storage, OS, time synchronization and UPS details match the approved site record. |
| IQ-NET-001 | LAN-first isolation | Clinical operation succeeds on the approved LAN with internet unavailable; no database port is externally exposed. |
| IQ-CFG-001 | Production-safe configuration | Configuration validation passes; development header authentication and placeholder secrets are disabled. |
| IQ-DB-001 | Database initialization | Migrations 001–024 apply once and all stored checksums match the release. |
| IQ-APP-001 | Application services | Liveness and readiness checks pass and no unexpected services listen on the host. |
| IQ-BACKUP-001 | Independent encrypted backup | Encrypted backup completes, hash evidence is retained and storage is independent of primary/standby. |
| IQ-RESTORE-001 | Restore verification | Backup restores into an isolated verification database and constraint checks pass. |
| IQ-FAIL-001 | Standby/failure behavior | Approved failover exercise meets recorded recovery objectives without treating replication as backup. |
| IQ-AUTH-001 | Access controls | Named accounts, least privilege, MFA for privileged activity and session revocation are demonstrated. |
| IQ-AUDIT-001 | Audit evidence | Synthetic registration, clinical, billing and administrative actions produce attributable audit evidence. |
| IQ-REMOTE-001 | Remote support boundary | Support is disabled by default; approved, time-bounded access is logged and expires automatically. |
| IQ-OPS-001 | Operations handoff | Local contacts, monitoring, incident response, downtime and recovery procedures are acknowledged. |

## Required evidence package

Retain the release manifest verification, redacted configuration report, host inventory, migration ledger, health outputs, backup/restore logs, network observations, screenshots where appropriate, deviation register, training acknowledgement and signed readiness decision. Evidence must contain no patient data or live credentials.

Passing this protocol authorizes only the defined synthetic pilot. It does not authorize clinical production use.
