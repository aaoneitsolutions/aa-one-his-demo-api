# AA ONE HIS Consolidated Readiness and Traceability Matrix v3.7

Assessment date: 29 November 2026  
Overall state: controlled design and synthetic demonstration stage

## Status vocabulary

| Status | Meaning |
|---|---|
| Established requirement | Documented with an ID and acceptance criterion; not necessarily implemented. |
| Implemented baseline | Code/schema exists in the core repository; runtime and user acceptance may remain pending. |
| Synthetic prototype | Navigable demonstration using invented data; no production capability claim. |
| Design candidate | Proposed schema or workflow not executed/validated in this workspace. |
| Externally validated | Written acceptance or certification from the accountable external authority. |
| Production authorized | Named accountable authorities approved release after all mandatory gates passed. |

## Workstream matrix

| Workstream | Requirements | Synthetic UI | Data model | Runtime validation | External validation | Production state |
|---|---:|---|---|---|---|---|
| Hospital SOA | SOA-001–012 | Available | Migration 029 candidate | Not executed | Finance/BIR/PhilHealth pending | Disabled/not authorized |
| PhilHealth YAKAP | YAK-001–012 | Available | Migration 030 candidate | Not executed | PhilHealth certification pending | Exchange disabled |
| DOH FHSIS | FHS-001–012 | Available | Migration 031 candidate | Not executed | DOH indicator/report validation pending | Submission disabled |
| Telemedicine | TEL-001–012 | Available | Migration 032 candidate | Not executed | Clinical/privacy/regulatory/vendor approval pending | Provider disabled |
| Government interoperability | INT-001–012 | Available | Migration 033 candidate | Not executed | Government conformance/authorization pending | Connections disabled |

The encounter-classification change ENC-001–009 is a cross-cutting foundation and requires integration into the executable core before these workstreams can depend on it.

## Cross-workstream traceability

| Business objective | Requirement sources | Core dependencies | Evidence required |
|---|---|---|---|
| Produce hospital-grade SOA | SOA-001–012 | Patient, encounter, inpatient, coding, billing, claims | Arithmetic, source-line reconciliation, finance acceptance, print snapshot and statutory-rule validation |
| Deliver primary care/YAKAP readiness | YAK-001–012 | Patient, OPD encounter, clinical, diagnostics, pharmacy, consent, audit | Current technical package, synthetic conformance tests and PhilHealth certification |
| Generate FHSIS reports | FHS-001–012 | Clinical/public-health sources, master data, audit | Official indicator definitions, deterministic aggregation, reconciliation and DOH acceptance |
| Conduct safe teleconsultation | TEL-001–012 | Appointment, encounter, clinical, pharmacy, referral, consent, security | Clinical safety, privacy impact assessment, vendor review, emergency drill and policy approval |
| Exchange government health data | INT-001–012 | Identity, encounter, clinical, consent, terminology, interoperability, audit | Published contracts, profile tests, security/privacy approval, data-sharing authority and government authorization |

## Mandatory readiness gates

| Gate ID | Gate | Passing condition | Current state |
|---|---|---|---|
| RDY-G01 | Requirements baseline | Scope, requirements, acceptance criteria, owners and open decisions approved | Draft/pending approval |
| RDY-G02 | Executable environment | Supported PostgreSQL, migrations, backend and frontend operate together | Not available in current workspace |
| RDY-G03 | Automated verification | Unit, integration, database, security and negative tests pass | Not run for migrations 029–033 |
| RDY-G04 | Synthetic end-to-end acceptance | Authorized users execute all representative synthetic workflows with evidence | Not run |
| RDY-G05 | Clinical safety | Hazards, mitigations, emergency/downtime procedures and residual risks approved | Pending |
| RDY-G06 | Privacy and security | DPIA, threat model, access review, penetration test and incident process approved | Pending |
| RDY-G07 | Finance and legal | Billing, tax, discounts, benefits, contracts and retention approved | Pending |
| RDY-G08 | Government/program validation | Applicable PhilHealth/DOH/government conformance and certification completed | Not obtained |
| RDY-G09 | Operational qualification | Training, monitoring, backup/restore, support and rollback exercises pass | Pending |
| RDY-G10 | Release authorization | Named accountable authorities approve the exact release/configuration | Not authorized |

## Gate acceptance criteria

| Acceptance ID | Gate | Criterion |
|---|---|---|
| AC-RDY-G01 | RDY-G01 | Every in-scope requirement has an owner, acceptance criterion, decision state and approved version. |
| AC-RDY-G02 | RDY-G02 | Clean installation applies all approved migrations and completes login plus representative read/write workflows. |
| AC-RDY-G03 | RDY-G03 | Required automated suites pass with retained logs and no unresolved release-blocking defect. |
| AC-RDY-G04 | RDY-G04 | Synthetic journeys reconcile clinical, operational and financial records and retain evidence references. |
| AC-RDY-G05 | RDY-G05 | Clinical governance accepts residual risks and emergency/downtime drills meet approved criteria. |
| AC-RDY-G06 | RDY-G06 | Security/privacy findings above the approved threshold are resolved and independently verified. |
| AC-RDY-G07 | RDY-G07 | Finance/legal owners sign the computations, forms, disclosures, retention and applicable statutory interpretation. |
| AC-RDY-G08 | RDY-G08 | Each claimed external capability has current written certification/acceptance for the exact version and scope. |
| AC-RDY-G09 | RDY-G09 | Staff competency, monitoring, restore and rollback evidence satisfies the approved operational protocol. |
| AC-RDY-G10 | RDY-G10 | Release record identifies version, manifest, configuration, approvals, known limitations and rollback decision. |

## Claim control

Permitted now:

- Requirements and acceptance criteria have been drafted.
- Synthetic navigable prototypes are available.
- Additive schema candidates have been prepared.
- External connections and recording remain disabled in their respective design candidates.

Not permitted now:

- Production-ready, clinically validated or hospital-accepted
- BIR-, DOH-, PhilHealth-, PHIE- or NHDR-compliant/certified
- YAKAP-certified EMR or accredited YAKAP clinic
- Official FHSIS reporting or government submission
- Live telemedicine provider
- Real-patient-data pilot

## Next execution program

1. Provision the supported PostgreSQL and application runtime in a controlled test environment.
2. Review migrations 029–033 for compatibility with the v2.3 core and correct all design findings.
3. Implement backend services, APIs, permissions and immutable audit events for approved requirements.
4. Integrate the browser workflows with authenticated APIs; remove static demo actions from the executable test build.
5. Run automated tests and synthetic end-to-end acceptance.
6. Obtain current official specifications and complete external qualification in approved test environments.
7. Conduct operational qualification and a separately authorized controlled pilot.

No disabled gate shall be enabled merely because the prototype or documentation is complete.
