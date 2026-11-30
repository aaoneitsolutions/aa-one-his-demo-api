# Identity Lifecycle Runbook

Privileged identity changes require MFA level 2, a specific permission, a requester who is not the target, and a separate approver. Supported actions are disable user, unlock user, force password change and revoke MFA.

- Disabling a user revokes active sessions.
- Forcing a password change revokes active sessions.
- Revoking MFA revokes registered MFA credentials and removes session elevation.
- Unlocking clears failed attempts and lock time; identity proofing must occur outside this API before approval.
- Access-review campaigns and items record periodic role review; campaign operating procedures and notifications remain to be integrated.

Before production use, define joiner/mover/leaver triggers, authoritative HR/credentialing sources, administrator separation, last-administrator protection, account recovery, dormant-account policy, periodic review frequency and incident escalation. This runbook is a control baseline, not evidence those procedures have been approved or executed.
