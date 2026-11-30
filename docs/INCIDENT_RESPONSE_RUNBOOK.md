# Incident Response Runbook

## Priorities

- **SEV1:** immediate threat to patient safety, widespread outage, confirmed major privacy/security incident or unrecoverable data risk.
- **SEV2:** major clinical/operational degradation, material security concern or limited data integrity risk.
- **SEV3:** contained degradation with a workaround and no known immediate safety impact.
- **SEV4:** minor defect or observation requiring tracked correction.

## Response sequence

1. Protect patient safety first; activate approved downtime procedures when system reliability is uncertain.
2. Declare the incident, identify an incident commander, record safety/privacy impact and preserve evidence.
3. Contain without destroying evidence. Do not improvise database changes or failover when split-brain risk exists.
4. Notify approved clinical, operations, privacy, security, management and regulatory contacts according to the current escalation matrix.
5. Investigate using correlation IDs, sanitized structured logs, metrics, audit events and infrastructure evidence. Do not copy clinical content into tickets or chat.
6. Mitigate, validate service/data integrity with authorized representatives, and communicate restoration status.
7. Resolve only after monitoring is stable and affected workflows are reconciled.
8. Complete an independently reviewed post-incident analysis with corrective-action owners and dates.

Contact lists, notification deadlines and regulatory decisions must be approved locally and kept outside this public template.
