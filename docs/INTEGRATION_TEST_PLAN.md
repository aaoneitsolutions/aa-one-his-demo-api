# PostgreSQL Integration and Concurrency Test Plan

Status: executable synthetic-data test plan. A test is validated only when its recorded run shows pass; the presence of test code alone is not a pass.

## Automated database scenarios

| Test ID | Requirement | Scenario | Pass condition |
|---|---|---|---|
| DB-INT-001 | HIS-PLAT-001 | Apply migrations 001–030 to an empty PostgreSQL 17 database. | All versions recorded once and no migration error. |
| DB-INT-002 | HIS-SEC-001 | Reference a patient from a different facility. | Composite foreign key rejects the transaction. |
| DB-CON-001 | HIS-IDEM-001 | Two transactions claim the same facility, operation and idempotency key. | One commits; the competing insert receives unique violation; one record remains. |
| DB-INT-003 | HIS-SAFE-001 | Start acceptance with non-synthetic data indicator. | Check constraint rejects the run. |
| DB-INT-004 | HIS-SAFE-001 | Executor attempts to approve the same release. | Independent-decision constraint rejects the insert. |

The runner creates an ephemeral database on loopback port 55432, applies migrations, executes tests, and destroys the volume. It must never be pointed at production or any database containing real patient data.

## Still required on target infrastructure

- API-to-database transaction and rollback tests for every module
- Concurrent stock deduction, dispense, bed assignment, receipt numbering and payment allocation
- Session revocation during active requests and permission changes
- Attachment scanner/object-store integration
- Standby lag, failover, independent backup and isolated restoration
- Sustained load, fault injection and recovery measurement against approved RPO/RTO
