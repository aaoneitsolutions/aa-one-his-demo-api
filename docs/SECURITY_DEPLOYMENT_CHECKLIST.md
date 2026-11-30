# Security Deployment Checklist

- Terminate TLS using an approved certificate and set HSTS only after HTTPS is confirmed end to end.
- Configure trusted proxy addresses explicitly before using client IP for rate limits or audit.
- Provision separate login roles that inherit only the runtime, migration, audit-reader or backup role required.
- Store database credentials, signing keys, backup recipients and MFA provider secrets outside source control.
- Configure and validate the approved Ed25519 MFA assertion provider; ordinary password login creates MFA level 0 sessions until successful step-up.
- Verify privileged endpoints reject MFA level 0 and insufficient permissions.
- Send authentication, emergency-access, audit-export, remote-support and recovery events to monitored storage.
- Approve retention, key rotation, emergency access, incident response, downtime and account recovery procedures.
- Run dependency, source, container, configuration, vulnerability and penetration testing on the release candidate.
- Complete the privacy impact assessment and Philippine compliance verification with qualified reviewers.

This checklist is an operational gate, not proof that any item has been completed.
