# AA ONE HIS Project Context

- Owner: AAONE IT SOLUTIONS; founder-led, software-first development.
- Product: LAN-first Hospital Information System for Philippine hospitals and clinics.
- Architecture: hospital-owned PostgreSQL and application server, primary/standby operation, independent encrypted backups, controlled remote support.
- Safety boundary: synthetic data only during development; no clinical-use, government-integration, or production-readiness claim without formal verification.
- Core principles: facility isolation, consent-based clinical sharing, independent facility finances, RBAC, audit evidence, versioned master data, ICD-10/RVS governance, idempotent financial writes.
- Current executable baseline: v4.5 connected synthetic encounter demonstration from queue and clinical documentation through diagnostic results, SOA and payment.
- Development priority: a stable, professional, integrated demonstration—not unrelated feature expansion.
- Philippine registration master data: PSA PSGC Q3 2026 snapshot is imported and exposed through facility-scoped cascading selectors; HMO entries are reference-only until payer verification.

Use `DEVELOPMENT_STATUS.md`, `ROADMAP.md`, `KNOWN_ISSUES.md`, and `CHANGELOG.md` before scanning historical packages.
