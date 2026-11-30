# v1.0 Release Readiness Matrix

Definitions: **implemented** means repository artifacts exist; **statically verified** means automated source/contract checks passed; **validated** means the complete behavior was demonstrated in the target hospital context. Static verification is not clinical or production validation.

| Requirement area | Repository state | Current evidence | Validation state |
|---|---|---|---|
| HIS-PLAT facility isolation and audit | Implemented | Migrations, services and automated source checks | Not hospital-validated |
| HIS-QMS pre-registration queue | Implemented | Migration, service and contract checks | AC-QMS-001 pending |
| HIS-DIAG manual results/uploads | Implemented baseline | Provenance, quarantine, hash and lifecycle checks | Scanner and user validation pending |
| HIS-CODE versioned ICD-10/RVS | Implemented baseline | Authorization/effective-version gates | Licensed master-data verification pending |
| HIS-INP inpatient/bed management | Implemented baseline | Assignment and discharge gates | Clinical workflow validation pending |
| HIS-PHAR medication safety | Implemented baseline | Allergy, dispense and administration gates | Pharmacist/clinician validation pending |
| HIS-INV inventory | Implemented baseline | Non-negative stock and atomic deduction checks | Operational validation pending |
| HIS-FIN billing/cashiering | Implemented baseline | Facility isolation and balance checks | Finance acceptance pending |
| HIS-CLAIM claims preparation | Implemented baseline | Validated, hashed export marked not submitted | PhilHealth submission not implemented or validated |
| HIS-SHARE consent-based sharing | Implemented baseline | Scope/revocation/access evidence; finance excluded | Privacy and multi-site validation pending |
| HIS-LIC licensing/remote support | Implemented baseline | Signature, entitlement, approval and expiry checks | Production key and secure-channel validation pending |
| HIS-RES primary/standby/backups | Reference implementation | Static configuration/script checks | Target-host drill pending |
| HIS-SAFE clinical safety | Proposed assurance process | Hazard register and safety-case template | Multidisciplinary review pending |
| HIS-COMP Philippine compliance | Verification register only | Review checklist | Legal/regulatory confirmation pending |

The release decision must reference criterion-level evidence. Blank, not-run, blocked or failed criteria cannot be interpreted as passed.
