# AA ONE HIS — Clinic Cloud Pilot Acceptance Checklist

**Clinic:** ____________________  **Environment:** Synthetic pilot  **Date:** __________

## 1. Ownership and privacy

- [ ] Clinic cloud account owner and billing contact recorded.
- [ ] Clinic identifies its Personal Information Controller and privacy contact.
- [ ] AA ONE managed-service contact recorded.
- [ ] Data Processing/Managed Services Agreement reviewed by clinic.
- [ ] Processing region and subprocessors documented.
- [ ] Privacy notice, retention and deletion rules approved.

## 2. Isolation and access

- [ ] Dedicated clinic tenant/database verified.
- [ ] Facility-scoped roles created and tested.
- [ ] MFA enabled for administrator accounts.
- [ ] AA ONE support access disabled by default.
- [ ] Temporary support access requires clinic approval and creates an audit event.
- [ ] Patient-level and financial-report permissions tested.

## 3. Workflow UAT with synthetic data

- [ ] Login and logout.
- [ ] New and existing patient registration.
- [ ] OPD, ER and IPD encounter routing.
- [ ] Laboratory and radiology orders/results.
- [ ] Clinical, nursing, consent and perioperative notes.
- [ ] Pharmacy, charges, billing, PhilHealth/HMO illustrative allocations.
- [ ] Professional-fee and doctor-settlement workflow.
- [ ] Management reports and printable statements.
- [ ] Audit-log review and export.

## 4. Resilience and operations

- [ ] Automated backup completed.
- [ ] Restore performed into a non-production environment.
- [ ] Restore evidence retained with date, operator and result.
- [ ] Recovery targets agreed (proposed pilot: RPO 24 hours, RTO 8 hours).
- [ ] Internet outage and support escalation procedure tested.
- [ ] Incident and breach contacts verified.

## 5. Go/no-go decision

**Pilot result:**  [ ] Accept  [ ] Accept with actions  [ ] Reject

Open actions / owner / due date:

__________________________________________________________________

Clinic representative: __________________  Date: __________

AA ONE representative: __________________  Date: __________

Privacy/legal reviewer: __________________  Date: __________

> This checklist authorizes only a controlled synthetic-data pilot. It does not authorize production patient data, government claims, or regulatory certification.
