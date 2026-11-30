# AA ONE HIS v1.0 Pilot Acceptance Plan

Status: proposed verification plan. A listed capability is not considered validated until its criterion has objective evidence and an authorized reviewer signs the release decision. Use synthetic data only.

## Entry gates

| Gate ID | Required evidence | Pass condition |
|---|---|---|
| GATE-01 | Approved SRS baseline | Every in-scope requirement has an owner and acceptance criterion. |
| GATE-02 | Environment inventory | Pilot topology, versions, time source, storage and network boundaries are recorded. |
| GATE-03 | Privacy and security review | No unresolved critical finding; high findings have approved treatment. |
| GATE-04 | Clinical safety review | No open critical clinical hazard; residual risks are reviewed by someone other than the owner. |
| GATE-05 | Recovery drill | Encrypted independent backup restores successfully and measured RPO/RTO are accepted. |
| GATE-06 | Training and support | Role-based training, escalation contacts and downtime procedures are approved. |

## Traceable acceptance criteria

| Requirement | Criterion ID | Synthetic acceptance test | Required evidence |
|---|---|---|---|
| HIS-QMS-001 | AC-QMS-001 | Issue a pre-registration ticket without creating a patient, then link it during registration. | API response, audit and status history. |
| HIS-DIAG-001 | AC-DIAG-001 | Enter a manual diagnostic result and attach a safe synthetic PDF; provenance remains manual. | Signed result, attachment hash and scan lifecycle. |
| HIS-CODE-001 | AC-CODE-001 | Record ICD-10 and RVS concepts from approved effective versions and reject an unauthorized version. | Version, concept and rejection evidence. |
| HIS-SHARE-001 | AC-SHARE-001 | Grant limited consent, read only granted clinical scope, revoke it, then deny access. | Consent and access-event records. |
| HIS-FIN-001 | AC-FIN-001 | Create equivalent transactions in two facilities and prove invoices, receipts and claims remain isolated. | Facility-filtered queries and denial evidence. |
| HIS-RES-001 | AC-RES-001 | Restore an encrypted independent backup in isolation and record measured RPO/RTO. | Checksums, restore log and resilience evidence. |
| HIS-SEC-001 | AC-SEC-001 | Deny cross-facility identifiers, revoked sessions and unauthorized permissions. | Automated and PostgreSQL integration results. |
| HIS-SAFE-001 | AC-SAFE-001 | Verify allergy, over-dispense, mismatched administration, double-bed and discharge gates. | Safety-test results and reviewed hazard log. |
| HIS-LIC-001 | AC-LIC-001 | Reject an expired or invalidly signed license and an unapproved remote-support request. | Control events and denial responses. |

## Exit rule

Pilot approval requires all mandatory gates and criteria to pass, no open critical hazard, documented treatment of every high risk, separate executor and decision maker, complete rollback/downtime procedures, and written confirmation of applicable Philippine regulatory obligations. This package does not itself establish legal compliance or clinical validation.
