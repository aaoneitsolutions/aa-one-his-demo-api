# Report Export Security Standard

Every export records facility, report and dataset version, purpose, requester, independent approver, recipient class, filter period, row count, suppression count, payload SHA-256, artifact location, access events and deletion deadline. Export generation fails closed when authorization, facility scope or required suppression cannot be established.

Artifacts are encrypted in transit and at rest, delivered through authenticated time-limited access and revoked when purpose or authorization ends. Email attachment delivery and shared public links are prohibited. Logs must not contain report content, patient identifiers, credentials or download tokens.
