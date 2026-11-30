# AA ONE HIS v4.6 Error-Recovery Tests

All tests use synthetic patients and the local PostgreSQL demonstration database.

| Test | Expected result |
|---|---|
| Refresh care workflow after queue or signed note | Encounter and completed steps are reconstructed from the API; no duplicate clinical record is created. |
| Select another encounter from history | URL changes to the selected patient encounter and its independent progress is loaded. |
| Repeat an idempotent diagnostic order | API returns the original operation result or a controlled conflict; no duplicate charge/result is accepted. |
| Expired session | User is returned to login and no protected data is rendered. |
| Temporary API interruption | Current form remains safe to retry; the error is shown without claiming completion. |
| Backup/restore rehearsal | Restored database contains schema, synthetic facility, demo user, and four v4.6 scenarios. |

Production qualification still requires facility UAT, security testing, approved downtime procedures, and Philippine compliance validation.
