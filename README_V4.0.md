# AA ONE HIS v4.0 — Transactional Hospital SOA

## Implemented and locally validated

- Create an itemized draft SOA from facility-scoped encounter charges.
- Snapshot patient, encounter, clinical, HCI, and professional-fee details.
- Calculate VAT exemption, discounts, assistance, PhilHealth allocations, patient responsibility, payments, and balance.
- Finalize a statement with an audit event and evidence record.
- Protect finalized financial and clinical content from later modification at database level.
- Post idempotent payments against a final SOA and issue a receipt reference.
- Read the statement with ordered lines and payment history.
- Require authenticated facility context and explicit permission for every endpoint.

## Validation result

- PostgreSQL migrations 001–036: recorded and tested.
- TypeScript build: passed.
- Automated tests: 47 passed, 0 failed, 2 skipped HTTP-process tests.
- Dependency audit: 0 known vulnerabilities at installation time.
- Test data: synthetic only.

## Boundaries

This is an engineering candidate, not authorization for clinical or production use. PhilHealth amounts are recorded allocations; no live PhilHealth eligibility check, claim submission, adjudication, certification, or government validation is claimed. Printable document rendering remains the next presentation-layer increment.

## API routes

- `POST /facilities/:facilityId/billing/patients/:patientId/encounters/:encounterId/soa`
- `GET /facilities/:facilityId/billing/soa/:soaId`
- `POST /facilities/:facilityId/billing/soa/:soaId/finalize`
- `POST /facilities/:facilityId/billing/soa/:soaId/payments`
