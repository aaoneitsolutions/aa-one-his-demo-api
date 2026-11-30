# API End-to-End and Module Concurrency Test Plan

Status: executable synthetic-data plan. Unconfigured or skipped scenarios are **not run**, never passed.

| Test ID | Requirement | Scenario | Pass condition |
|---|---|---|---|
| API-E2E-001 | HIS-SEC-001 | Anonymous access, authenticated own-facility access, cross-facility access, logout and token reuse | Anonymous/cross-facility/revoked requests denied; own facility allowed. |
| API-E2E-002 | HIS-IDEM-001 | Replay identical patient registration with one idempotency key | Both responses identify the same synthetic patient. |
| DB-CON-002 | HIS-INV-001 | Two transactions each deduct 7 from stock quantity 10 | One succeeds, one affects zero rows, final quantity is 3. |
| DB-CON-003 | HIS-INP-001 | Two admissions compete for one bed | One assignment commits and one unique violation occurs. |
| DB-CON-004 | HIS-FIN-001 | Two cashier transactions use the same facility receipt number | Exactly one receipt commits. |
| DB-INT-005 | HIS-AUTH-001 | Revoke a session and end a role assignment | Both disappear from active authorization queries. |
| DB-INT-006 | HIS-AUD-001 | Write audit evidence inside a failed transaction | Rollback leaves no partial evidence. |

API tests require a running migrated application seeded with a dedicated synthetic user having only test permissions. Required variables are `RUN_API_E2E=1`, `API_E2E_BASE_URL`, `API_E2E_FACILITY_CODE`, `API_E2E_FACILITY_ID`, `API_E2E_USERNAME`, and `API_E2E_PASSWORD`.

Database concurrency tests run with the isolated PostgreSQL runner introduced in v1.1. The runner and API tests must never target production or real patient data.
