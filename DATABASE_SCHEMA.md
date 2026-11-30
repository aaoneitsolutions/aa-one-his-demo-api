# Database Schema

Current migration level: **039**.

| Schema | Responsibility |
|---|---|
| `platform` | Facilities, users, roles, sessions, permissions, audit, idempotency, sequences |
| `master_data` | Versioned controlled terminology and master data |
| `patient` | Patient identity, names, identifiers, representatives, duplicates |
| `encounter` | OPD, ER, inpatient, diagnostic encounters and QMS |
| `clinical` | Clinical documentation, diagnostics, coding, attachments |
| `inpatient` | Admission, beds and discharge workflow |
| `pharmacy`, `inventory` | Medication safety and stock control |
| `billing` | Charges, invoices, payments, refunds and immutable SOA snapshots |
| `claims` | Versioned claim-preparation exports; no submission |
| `sharing` | Consent-scoped multi-facility clinical sharing |
| `primary_care` | YAKAP/Konsulta candidate readiness |
| `public_health` | FHSIS candidate reporting and quality gates |
| `telemedicine` | Appointment and safety-readiness foundations |
| `interoperability` | Qualification evidence and disabled connection gates |
| `assurance`, `operations` | Acceptance, release evidence and incident management |

Migration 036 adds `billing.soa_payment_allocation` and database enforcement protecting finalized SOA content. Every new database change must use the next sequential transactional migration and preserve facility-scoped foreign keys.

v4.2 required no schema migration. v4.3 adds migration 037 with facility-scoped registration profile and encounter intake routing. v4.4 adds migration 038 for expanded registration, versioned form templates, immutable form snapshots, signature/event evidence and authenticated clinical-note digests.
v4.6.1 adds migration 039 for versioned PSA PSGC areas and HMO/company reference data. Migrations 040–042 add management/reporting and administration permissions; reporting and user administration are facility-scoped. Migration 042 uses the existing platform user, credential, role, and user-role tables. The imported Q3 2026 snapshot is reference master data and must be refreshed only through an approved, versioned import.
