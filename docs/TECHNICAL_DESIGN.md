# Core Platform Technical Design v2.3

AA ONE HIS is a modular, facility-scoped, LAN-first hospital information system baseline. PostgreSQL is the source of record; NestJS services enforce transaction, authorization and evidence rules. The design supports founder-led incremental delivery without representing proposed integrations or unexecuted verification as validated capability.

## Trust boundaries

- Every protected request resolves an authenticated user, active session, facility and permission from PostgreSQL.
- Facility identifiers are carried through foreign keys and service queries; cross-facility sharing uses explicit consent grants rather than bypassing isolation.
- Finances are never included in clinical sharing.
- Clinical uploads remain quarantined until hash confirmation and scanner-controlled release.
- Signed clinical records use correction/history paths instead of destructive changes.
- Backup replication, independent backup copies and release approval are separate controls.

## Current modules

Platform, authentication, patient identity, encounters, QMS, clinical diagnostics, attachments, coding, inpatient, pharmacy, inventory, billing, claims preparation, consent sharing, licensing/support control, resilience evidence and assurance evidence are present in the repository.

## Required validation before pilot

PostgreSQL integration/concurrency tests, target-host infrastructure and recovery drills, independent security/privacy review, clinical safety scenario review, performance/load verification, training, downtime rehearsal, Philippine compliance verification and authorized acceptance sign-off. Until those are complete, all functionality remains a development release candidate and no real patient data may be used.

## v1.1 integration-test architecture

The test harness uses a loopback-only, temporary PostgreSQL 17 instance. It applies the same ordered migration files as the application, then uses independent database connections for actual transaction contention. Database tests are opt-in through `RUN_POSTGRES_INTEGRATION=1`; a default skip prevents an absent or accidental database from being reported as a successful run.

v1.2 adds black-box HTTP lifecycle tests and separate-connection races for inventory, beds and cashier receipt numbers. API tests require an explicitly configured synthetic facility/user and are opt-in through `RUN_API_E2E=1`. This prevents an unconfigured endpoint or accidental environment from being treated as verified.

v1.3 adds database-backed login throttling, session MFA assurance levels, MFA gates on privileged security endpoints, emergency-access and audit-export approval evidence, secure API response headers, and database role templates. Password login still creates MFA level 0; an approved WebAuthn or identity-provider assertion service must elevate sessions only after validated proof.

v1.4 implements an external-provider step-up adapter using Ed25519-signed, short-lived assertions bound to a one-time hashed challenge and the active session user. Unique assertion identifiers prevent replay, and MFA expiry is evaluated for each protected request. Identity actions require MFA level 2, requester/target separation and an independent approver. Provider configuration, interoperability, recovery and key-rotation tests remain deployment gates.

v1.5 adds low-cardinality in-process request metrics, privacy-minimized JSON request logs, minimal liveness/readiness responses, token-protected Prometheus output, database pool indicators, alert/dashboard templates and controlled incident evidence. In-process counters reset on restart and are not a durable telemetry store; production forwarding, retention, redundancy and notification delivery require external validation.

v1.6 adds deterministic file manifests, Ed25519 detached signatures, path-safe verification, production configuration checks, host preflight, serialized forward-only migrations with applied-file checksum enforcement, and upgrade/rollback evidence. The included signature uses a development release-candidate key and must be replaced by an AAONE-controlled production signing process.

## v1.7 controlled pilot qualification

v1.7 adds a synthetic-only pilot-site boundary, traceable installation qualification checks, objective evidence references, independent execution/review, controlled deviations and an explicit readiness decision. These structures distinguish proposed controls from executed evidence: their presence does not prove that a pilot site has been installed, qualified or approved.

## v1.8 UAT, training and operational readiness

v1.8 records role-based synthetic UAT scenarios, independently assessed competency, objective operational gates and a separate authorization decision. Its schema deliberately prohibits production authorization; completed records remain evidence for the limited synthetic qualification scope only.

## v1.9 production readiness and go-live governance

v1.9 records current gate evidence, constrained risk decisions, independently witnessed authorization, separated cutover command/execution and evidence-based hypercare reviews. The controls require an external accountable production authorization reference; package generation alone cannot grant it.

## v2.0 continuous assurance

v2.0 adds recurring independently reviewed controls with evidence expiry, safety-signal tracking, assessed and reversible change governance, and controlled data exit. These are operating structures only and do not establish that any facility is live or compliant.

## v2.1 migration and interoperability governance

v2.1 adds authorized migration runs, versioned mappings, count reconciliation, disabled-by-default facility endpoints and idempotent message envelopes. These controls do not claim compatibility with a particular external system or authorize real-data exchange.

## v2.2 reporting governance

v2.2 adds facility-scoped versioned datasets and reports, independent export approval, time-bounded artifacts, integrity hashes, suppression evidence and lineage. It explicitly excludes unvalidated clinical decision support.

## v2.3 human factors and accessibility

v2.3 adds synthetic usability studies, role/task evidence, use-error and UI-hazard tracking, accessibility criteria and prototype-only decisions. The evidence model structurally prevents these records from authorizing clinical use.
