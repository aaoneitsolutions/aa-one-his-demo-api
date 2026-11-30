# Changelog

## 4.5.0

- Added connected synthetic encounter workflow.
- Connected queue/triage, consultation, diagnostic order/result and procedure documentation.
- Connected encounter charges to transactional SOA creation and finalization.
- Connected final SOA to synthetic cashier payment and receipt generation.

## 4.4.0

- Expanded patient registration fields and privacy-notice acknowledgement.
- Added versioned digital form library and eight synthetic templates.
- Added patient, guardian, representative and witness signature capture.
- Added immutable form snapshots, signature hashes and append-only lifecycle events.
- Added signed, refusal, revocation and emergency-exception outcomes.
- Strengthened clinician note authentication with role, attestation and content digest.
- Added nursing, physician, pre-op, intra-op and post-op documentation workspace.

## 4.3.0

- Added live existing-patient search and synthetic new-patient registration.
- Added explicit OPD, ER, inpatient-admission and external-diagnostic intake routes.
- Added outside referral/request details and selectable laboratory/imaging services.
- Added five reusable synthetic patients and a tested synthetic diagnostic encounter.
- Added migration 037 for registration profiles and facility-scoped intake details.

## 4.2.0

- Connected the SOA interface to authenticated facility-scoped PostgreSQL APIs.
- Added SOA list, detailed statement and payment-history presentation endpoints.
- Added permission-protected print/reprint event recording and audit evidence.
- Replaced hardcoded billing content with live immutable snapshot rendering.
- Added deterministic synthetic inpatient SOA demonstration data and professional print layout.
- Verified totals, 15 charge lines, four payments, first print and reprint behavior end to end.

## 4.1.0

- Served the established prototype from the application for same-origin LAN operation.
- Replaced static credential comparison with PostgreSQL-backed login and bearer sessions.
- Added protected session identity, database readiness state and server-side logout.
- Added a production-blocked, synthetic-facility-only demo account bootstrap.
- Corrected a circular database-token import discovered during real server startup.
- Validated UI, health, login, session and logout against PostgreSQL.

## 4.0.0

- Added transactional Hospital SOA API workflow.
- Added charge-derived itemized HCI/professional-fee snapshots and allocation calculations.
- Added finalized SOA database immutability enforcement.
- Added idempotent SOA payment allocation, receipt references, balances and audit evidence.
- Advanced schema ledger to migration 036.
- Validated 47 tests against local PostgreSQL with zero failures.

## 3.9.0

- Executed migrations 001–035 in PostgreSQL and corrected migration 028 schema reference.
- Added authenticated, read-only readiness endpoints for SOA, YAKAP, FHSIS, Telemedicine and Interoperability.

## 3.8.0

- Integrated candidate migrations 031–035 and cumulative synthetic prototype.
## v4.6.0

- Restored workflow completion state from PostgreSQL after refresh.
- Added encounter-history selection to the connected-care workflow.
- Added OPD, ER, inpatient, and diagnostics synthetic scenario seeding.
- Added recovery test matrix, backup/restore rehearsal evidence, and client demo runbook.
## v4.6.1

- Added Philippine address selectors with cascading province, city/municipality, and barangay fields.
- Added selectable HMO/company directory entries commonly encountered in the Philippine market, plus self-pay and other options.
## v4.7.0 — Management reporting backend

- Added protected `GET /api/v1/facilities/:facilityId/reports/summary` endpoint.
- Added reports.read/reports.export permissions and migration 040.
- Added audit evidence for report views and PostgreSQL aggregates for patient, encounter, diagnostics, inpatient, billing, and doctor revenue views.

## Hosted dashboard deployment — 2026-11-30

- Published the complete v4.6 dashboard prototype to the existing `aa-one-his-demo` Vercel project.
- Updated the hosted prototype API base to the Render API while retaining the prior Vercel deployment as rollback fallback.

## 2026-11-30 — Synthetic billing journeys

- Added migration 046 for two end-to-end synthetic demonstrations: OPD/diagnostics and inpatient appendectomy.
- Included sample ICD-10/RVS coding, clinical notes, accommodation, charges, invoices, PhilHealth and HMO coverage, and claim snapshots.
- Added professional-fee and income-share provider settlement tables with synthetic employed and visiting-doctor examples.
- Added final synthetic SOA snapshots for the OPD and inpatient journeys so the printable SOA screen has demonstration statements.
- Added synthetic physician assessments, nursing notes, diagnostic orders/results, pre-op, intra-op, recovery-room, post-op and discharge documentation.
