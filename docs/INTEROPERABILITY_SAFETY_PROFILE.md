# Interoperability Safety Profile

Interfaces are disabled by default and approved per facility, endpoint, direction and data scope. Authenticate peers, encrypt transport, restrict networks, rotate credentials and retain low-risk metadata without logging clinical payloads or secrets.

Every message has a stable external identifier, payload hash, correlation identifier, validation result and terminal disposition. Duplicate delivery must be idempotent; retries cannot duplicate clinical or financial actions. Invalid or unexpected messages are rejected or quarantined, never partially applied. Consent and facility boundaries are evaluated before disclosure. External claims submission remains outside scope unless separately validated and authorized.
