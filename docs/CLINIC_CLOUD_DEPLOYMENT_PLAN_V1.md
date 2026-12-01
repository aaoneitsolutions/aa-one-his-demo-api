# AA ONE HIS — Small Clinic Cloud Deployment Plan v1.0

**Status:** Proposed pilot plan · synthetic data only until approved

## Recommended operating model

The clinic owns its cloud account and remains the Personal Information Controller. AA ONE IT SOLUTIONS operates the HIS as a managed service provider/Personal Information Processor under a written agreement. Each clinic receives an isolated application, database, storage, backup set, users, roles and audit trail.

AA ONE support access is disabled by default and enabled only with clinic approval, time limits and audit logging.

## Minimum production controls

- Dedicated clinic tenant and database; no cross-clinic queries.
- TLS for all connections, encryption at rest, MFA for administrators.
- Facility-scoped RBAC for doctors, nurses, registration, billing and management.
- Immutable audit events for record access, exports, coding, billing and administrator actions.
- Encrypted automated backups plus an independently tested restore copy.
- Defined recovery targets: proposed RPO 24 hours and RTO 8 hours for the pilot.
- Session timeout, password reset, least privilege and support-access approval.
- No real patient data in development, screenshots, training or demonstrations.

## Privacy and contract requirements

The clinic and AA ONE must execute a Data Processing/Managed Services Agreement covering purpose, duration, data categories, data subjects, instructions, geographic processing location, confidentiality, security, subprocessors, breach handling, retention/deletion, audit rights, return of data and termination. The clinic should obtain professional Philippine privacy/legal review before production.

## Pilot gates

1. Clinic identifies its privacy officer/contact and approves the data inventory.
2. Cloud account, region, tenant and backup ownership are documented.
3. Synthetic-data workflow passes login, registration, OPD, diagnostics, IPD, billing and reporting tests.
4. Restore test succeeds and evidence is retained.
5. User roles and support-access procedure are approved.
6. Privacy notice, retention schedule and incident contacts are approved.
7. Only then may a controlled production pilot begin.

## Explicit exclusions

This document is not legal advice, NPC accreditation, PhilHealth certification or a guarantee of compliance. Official code files, payer rules and clinic policies must be validated before use.
