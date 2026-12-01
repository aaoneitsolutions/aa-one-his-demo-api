# Roadmap

1. **v4.1 — Demo integration:** completed for login, session identity, readiness and logout.
2. **v4.2 — SOA presentation:** completed for authenticated statement selection, live itemization, payment history, printable layout and audited print/reprint events.
3. **v4.3 — Patient intake foundation:** completed for existing/new patient registration and OPD, ER, inpatient-admission and external-diagnostic routing. Downstream clinical, diagnostic, charging and payment steps remain for the complete end-to-end demonstration.
4. **v4.4 — Digital records foundation:** completed for expanded registration, versioned form templates, signatures, immutable snapshots, refusal/revocation/emergency exceptions, authenticated notes and perioperative record types.
5. **v4.5 — End-to-end hospital demo:** completed for intake handoff → QMS/triage → consultation → diagnostic order/result → clinical/procedure record → charges → SOA → payment.
6. **v4.6 — Stability:** automated HTTP lifecycle tests, error recovery, concurrency checks, backup/restore demonstration and demo runbook.
7. **Later controlled tracks:** YAKAP/Konsulta, FHSIS, Telemedicine and government interoperability only after current specifications and external validation requirements are verified.
8. **v4.6.1 — Philippine master data:** completed for PSA PSGC Q3 2026 import, cascading registration address selectors, and HMO/company reference selections. Next recommended task is to run the guided client demo and capture UAT evidence.
9. **v4.7 — Management reporting:** workspace and report catalogue preview completed; next increment will connect facility-scoped PostgreSQL queries, RBAC permissions, audit events, and scheduled/export formats.
10. **v4.7.1 — User administration:** completed employee account creation, role listing/assignment, secure temporary credentials, and facility administration access controls.
11. **v4.8 — Clinic cloud pilot:** onboarding package completed; next work is clinic-specific tenant provisioning, privacy/legal review, backup-restore test, and synthetic-data UAT before any live patient data.
## v4.9 validation complete

- Connected clinical-to-billing synthetic journeys and migrations 046–049 validated on an isolated Neon branch.
- All 9 enabled PostgreSQL integration tests pass.
- Remaining work is frontend/API deployment verification and hospital-specific approval of code, payer, service and tariff master data.
