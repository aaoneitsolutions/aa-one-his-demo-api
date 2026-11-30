# AA ONE HIS Recovery Runbook v0.15

Status: reference baseline only. Validate commands, roles, networking, storage, RPO and RTO on the target hospital infrastructure before approval.

## Operating rules

- Keep the application LAN-first. Database networks are internal and never published directly.
- Maintain at least one encrypted backup on infrastructure independent from both primary and standby hosts.
- Never treat replication as a backup; corruption and operator errors can replicate.
- Require a named incident commander and a separate failover approver. Record every drill or event through the resilience evidence API.
- Never place production credentials in this repository. Provision Docker secret files out of band with restrictive permissions.

## Backup verification

1. Generate an encrypted custom-format database dump and globals export using `encrypted-backup.sh`.
2. Copy the encrypted artifact and checksum to an offline or immutable independent target.
3. Verify the checksum before decryption.
4. Restore into a disposable isolated PostgreSQL instance with no application or external network access.
5. Run all migrations, database constraint tests, row counts, critical foreign-key checks, and synthetic clinical workflow tests.
6. Record measured RPO, RTO, checks performed, and outcome. A backup is not considered recoverable until a restore test passes.

## Failover

1. Confirm primary failure and rule out a network partition. Fence the old primary before promotion to prevent split brain.
2. Confirm standby replay position and estimate potential data loss.
3. Obtain approval from a person other than the executor.
4. Promote the standby using the approved PostgreSQL procedure for the deployed platform.
5. Redirect the application database endpoint, verify writes, authentication, audit, outbox, QMS, clinical and billing smoke tests.
6. Record the event, timestamps, data-loss estimate and result. Rebuild the former primary as a new standby; never rejoin it without reinitialization.

## Recovery acceptance

- Documented RPO and RTO targets are approved by hospital leadership.
- Quarterly restore drills and at least semiannual failover drills pass.
- Backup encryption keys have tested escrow and recovery procedures.
- Monitoring alerts reach on-call staff and are acknowledged during a drill.
- Philippine privacy, retention and breach-response obligations are verified by qualified reviewers.
