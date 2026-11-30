# User Acceptance Test Protocol v1.0

Status: proposed, synthetic-data-only protocol. It is not evidence of execution or production authorization.

| Requirement ID | Role/workflow | Acceptance criterion |
|---|---|---|
| UAT-QMS-001 | Reception/QMS | User completes pre-registration queue flow with correct state, timestamps and audit evidence. |
| UAT-REG-001 | Registration | User creates and resolves a synthetic patient record without uncontrolled duplicates. |
| UAT-CLN-001 | Clinician | User records, signs and corrects clinical documentation through controlled amendment. |
| UAT-DIA-001 | Diagnostics | User records a manual result and approved upload with provenance and quarantine controls. |
| UAT-COD-001 | Coding | User selects only approved versioned ICD-10/RVS concepts and retains snapshots. |
| UAT-IPD-001 | Inpatient | User admits, assigns a bed and discharges only after required gates. |
| UAT-PHM-001 | Pharmacy | Allergy, over-dispensing and mismatched administration conditions are blocked. |
| UAT-INV-001 | Inventory | Concurrent synthetic deductions cannot create negative stock. |
| UAT-FIN-001 | Cashier | Receipt uniqueness, balance, refund and facility isolation controls operate as specified. |
| UAT-SHR-001 | Records officer | Consent scope and expiry limit sharing while finances remain facility-independent. |
| UAT-ADM-001 | Administrator | Least privilege, MFA, revocation, audit export and emergency access controls are demonstrated. |
| UAT-DWN-001 | All roles | Users follow downtime and reconciliation procedures without inventing or losing transactions. |

Each scenario requires a named executor, expected and observed results, objective evidence, linked requirement ID and deviation record where applicable. Critical safety or privacy failures stop UAT. Passing UAT confirms only the approved synthetic scenarios and release; it does not validate every workflow or authorize live patient use.
