# Controlled Upgrade Runbook

1. Obtain hospital change approval with separate approver and executor, maintenance window, communications and downtime plan.
2. Verify the release signature against an AAONE-controlled production public key. The included development key is not a production trust anchor.
3. Run configuration and host preflight checks. Resolve every failed or blocked gate.
4. Complete and verify an encrypted independent backup and an isolated restore rehearsal appropriate to the change risk.
5. Record current application/schema versions, replication health, storage headroom and baseline clinical workflow checks.
6. Stop writes or activate the approved maintenance mode. Do not permit concurrent migrators.
7. Run the serialized migration runner. It holds a PostgreSQL advisory lock and refuses changed checksums for applied migrations.
8. Deploy application artifacts, restart in controlled order, then validate readiness, authentication, facility isolation and critical synthetic workflows.
9. Monitor errors, latency, pool waiting, replication, storage and clinical escalation channels throughout the observation window.
10. Record success or invoke the approved rollback boundary. Database restoration is a separate destructive decision and requires verified evidence and authorization.

Forward-only database migrations mean an application rollback may be safe only when the prior application is schema-compatible. Otherwise use a tested forward fix or authorized database restoration. Never infer rollback safety from version numbers alone.
