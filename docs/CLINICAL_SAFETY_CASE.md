# Clinical Safety Case — Working Baseline

This is a proposed safety-case structure, not a certification. It must be reviewed by authorized hospital clinical, nursing, pharmacy, laboratory, privacy, security and operations representatives before pilot use.

## Safety claim

AA ONE HIS may enter a controlled synthetic-data pilot only when objective evidence shows that its implemented safeguards reduce identified hazards to an explicitly accepted residual risk and that users retain safe downtime and escalation paths.

| Hazard | Potential harm | Implemented control | Evidence still required |
|---|---|---|---|
| HAZ-001 wrong-patient selection | Care recorded for another patient | Facility-scoped identity, duplicate review and explicit merge evidence | Usability and concurrent duplicate tests. |
| HAZ-002 altered signed clinical record | Clinical decisions rely on changed information | Immutable signed notes/summaries and correction history | PostgreSQL trigger and role-bypass testing. |
| HAZ-003 unsafe medication action | Allergy, excess dose or incorrect administration | Allergy, remaining-quantity, stock and order-match gates | Clinician/pharmacist scenario validation. |
| HAZ-004 unavailable or stale system | Delayed care or data loss | LAN-first design, standby, encrypted backup and recovery runbook | Full failover and restore drill on target hardware. |
| HAZ-005 inappropriate record sharing | Privacy breach or incomplete context | Explicit consent scope, expiry/revocation and access evidence | Privacy review and adversarial access tests. |
| HAZ-006 malicious diagnostic file | Compromised workstation or unavailable record | Quarantine, hash verification and scanner-only release | Integrated scanner validation. |

Production or live-patient use remains prohibited until the hospital accepts the safety case, verifies Philippine compliance, completes training, validates infrastructure, and signs the release decision.
