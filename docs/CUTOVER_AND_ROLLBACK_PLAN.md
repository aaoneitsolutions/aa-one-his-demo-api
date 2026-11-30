# Cutover and Rollback Plan

The approved plan identifies the exact release, facility, maintenance window, command authority, executor, communications lead, clinical safety lead, backup evidence, reconciliation owner and rollback decision point. The commander and executor must be different people.

Before cutover, verify the signed artifact, configuration, time synchronization, capacity, monitoring, user access, current backup and isolated restore evidence. Freeze uncontrolled changes and record baseline counts without exposing patient data. During cutover, timestamp every step and stop on integrity, migration, safety, privacy or recovery failure.

Application rollback is allowed only within the documented database compatibility boundary. Database downgrade is not automatic. Where schema/data compatibility is lost, use an approved forward fix or verified restore with explicit data-loss and reconciliation assessment. Cutover cannot resume after abort without a new documented authorization.
