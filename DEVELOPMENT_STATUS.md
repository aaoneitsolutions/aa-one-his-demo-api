# Development Status

## Validated locally

- PostgreSQL migrations 001–038 executed with no ledger gaps.
- Core patient, encounter, QMS, clinical, inpatient, pharmacy, inventory, billing, claims-preparation, sharing, security, resilience, assurance, and operations foundations.
- Transactional SOA creation, facility-scoped retrieval, finalization, immutable finalized content, payment allocation, balance calculation, permission checks, idempotency, and audit evidence.
- Candidate readiness visibility for YAKAP, FHSIS, Telemedicine, and Government Interoperability; all external operations disabled.
- TypeScript build passed; 47 automated tests passed, 0 failed; 2 HTTP-process tests skipped.
- Same-origin UI delivery, PostgreSQL-backed login, protected session identity, service readiness display and session-revoking logout validated end to end.
- Billing navigation now loads facility-scoped SOA lists and immutable statement details from PostgreSQL, including itemized HCI/professional fees, allocations, payments and balances.
- Authorized print and reprint actions are recorded as SOA events and audit evidence before the browser print dialog opens.
- Local PostgreSQL-backed login was reverified at the integrated application address after restoring the stopped application service.
- Patient intake now supports existing-patient search, new synthetic patient registration, and audited OPD, ER, inpatient-admission, and external-diagnostic encounter creation.
- Five synthetic patients provide repeatable OPD, ER, inpatient, diagnostic and pediatric demonstration starting points.
- Expanded registration captures identity, communications, representative, accessibility and coverage fields with privacy-notice acknowledgement.
- Eight versioned synthetic form templates support patient, guardian, representative and witness signature capture; finalized snapshots and signature records are immutable.
- Signed, refused, revoked and emergency-exception consent outcomes are recorded with append-only events and audit evidence.
- Nursing, physician, pre-op, intra-op and post-op notes use separate clinician authentication with content hashes and attestations.
- A connected encounter workspace executes queue issuance, authenticated triage and consultation, diagnostic order/final result, procedure documentation, charges, finalized SOA and payment against PostgreSQL.
- The validated synthetic v4.5 journey produced queue token `DX-001`, final diagnostic result, `SOA-2026-0000001`, `RCPT-2026-0000001` and zero remaining balance.

## Proposed or not yet validated

- Medication administration, bed management and procedure scheduling remain outside the connected v4.5 demonstration workspace.
- Broader clinical and operational module screens remain to be connected for the complete end-to-end hospital demonstration.
- Live PhilHealth, DOH FHSIS, PHIE, or telemedicine-provider connectivity.
- Government/payer certification, clinical validation, production qualification, and real-patient-data authorization.

## v4.8 Clinic cloud pilot

- Prepared `docs/CLINIC_CLOUD_DEPLOYMENT_PLAN_V1.md` and `docs/CLINIC_CLOUD_ONBOARDING_QUESTIONNAIRE.md`.
- Recommended model: clinic-owned cloud account with an isolated tenant and AA ONE managed-service access under a written data-processing agreement.
- Not yet validated: clinic requirements, cloud region/account ownership, privacy/legal review, restore evidence, uptime targets, and production authorization.
## Hosted full-dashboard deployment (2026-11-30)

- The complete `prototype` dashboard is now configured for the Render API (`https://aa-one-his-demo-api.onrender.com/api/v1`) instead of the localhost API.
- Promoted to the existing Vercel project `aa-one-his-demo`; the previous deployment remains available in Vercel history for rollback.
- Preview and production deployments completed with Vercel status `READY`. Browser login and live PostgreSQL workflows require the Render service to remain ready and the configured synthetic demo credentials.

## v4.6 Stability and demonstration readiness

Implemented persisted care-workflow reconstruction, encounter-history selection, four synthetic scenario seeds, recovery-test documentation, backup/restore evidence, and a guided client runbook. Local API and UI build successfully; public internet hosting remains intentionally out of scope.

## v4.6.1 Philippine master data

## Synthetic demonstration journeys

- Added migration 046 with idempotent OPD/diagnostics and inpatient/surgery journeys.
- Seeds synthetic patients, encounters, ICD-10/RVS coding, signed clinical notes, ward/room/bed assignment, charges, invoices, PhilHealth/HMO coverage and claim snapshots.

## v4.9 connected clinical-to-billing validation

- Migrations 046–049 now apply successfully on the isolated Neon test branch.
- Synthetic OPD, ER, inpatient/surgery and diagnostics scenarios seed repeatably, including signed clinical chart samples and peri-operative notes.
- PostgreSQL integration suite passed 9/9 enabled concurrency, authorization, integrity, migration and assurance tests.
- Demo administrator provisioning succeeds with the configured synthetic-only password policy.
- All values are demonstration-only and must not be used for reimbursement or clinical care.
- Added migration 047 for hospital-employed, visiting and income-share provider profiles, professional-fee allocation and period settlement snapshots.
- Added migration 049 with linked synthetic clinical chart and perioperative documentation for the OPD and inpatient journeys.

- Imported the attached PSA PSGC Q3 2026 publication data into the versioned master-data store: 18 regions, 82 provinces, 1,642 city/municipality records, and 42,010 barangays.
- Added facility-scoped PSGC lookup API and registration cascading selectors for province, city/municipality, and barangay; the UI retains a safe static fallback when the API is unavailable.
- Added a controlled Philippine HMO/company list and database seed path. These are reference selections only and are not proof of payer accreditation or eligibility.
- Added a management Reports workspace covering patient-wise, visit-wise, laboratory, radiology, inpatient, surgery/services, revenue, and doctor-wise revenue report previews with period/category filters and synthetic CSV export.
- v4.7 reporting backend now exposes a facility-scoped, management-permissioned PostgreSQL summary endpoint with view audit evidence for patient census, encounters, diagnostics, inpatient status, billing totals, and doctor revenue.
- Reports UI now loads live patient and financial endpoints, supports date filters, detailed tables, CSV export, printing, and separate patient/financial permission responses.
- Added facility administration for employee user listing, role listing, secure temporary-password account creation, role assignment, forced password change, and audit evidence.
