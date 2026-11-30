# AA ONE HIS v4.6 Guided Client Demonstration

## Access

Run the local service on the demonstration workstation, open Firefox, and use `http://localhost:3000`. The tablet address is available only while the workstation is powered on and connected to the same network. This build is synthetic and not for clinical use.

Demo facility: `DEMO-QZ`  
Username: `demo.admin`  
Password: `AAOne-Demo-2026!`

## Walkthrough

1. Sign in and open Patient Registration & Intake.
2. Select an existing synthetic patient and choose the encounter destination: OPD, Emergency, Inpatient admission, or External diagnostic request.
3. Continue to Digital Forms and show the consent/signature boundary.
4. Open Connected Care Workflow. Use Encounter history to switch between the four prepared scenarios.
5. For OPD, demonstrate queue, triage, clinician note, diagnostic order, signed care note, SOA, and synthetic payment.
6. For ER, explain emergency triage and disposition; do not present the synthetic workflow as a real emergency protocol.
7. For Inpatient, demonstrate the pre-/intra-/post-procedure documentation choices and independent billing record.
8. For Diagnostics, demonstrate a request from an outside hospital and manual result entry with provenance.
9. Refresh the page and show that completed steps are restored from PostgreSQL.
10. Open the printable SOA and explain that values are synthetic and not a PhilHealth claim.

## Recovery demonstration

Refresh after each major step, select a different encounter, and retry only after confirming the prior result. If the service is stopped, the UI must show an error; restart the service and reload. Never enter real patient information.

## Closing statement

AA ONE HIS is a founder-led software demonstration. Government integrations, payer certification, production security approval, and facility-specific policies remain validation gates.
