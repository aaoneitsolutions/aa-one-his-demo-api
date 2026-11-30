# Observability Privacy Standard

Application request logs contain timestamp, severity, event, correlation ID, HTTP method, route template, status and duration only. They must not contain request/response bodies, query values, path parameter values, patient identifiers, names, credentials, session tokens, MFA assertions, attachment names, clinical text or financial details.

Metrics use bounded route templates rather than raw URLs to prevent patient IDs and unbounded label cardinality. Health endpoints disclose only `ok`, `ready` or `not_ready`. Metrics require a monitoring token and should also be restricted to the internal monitoring network.

Retention, access, export, integrity protection and disposal of logs/metrics require privacy, security and legal approval. Production log forwarding, alert delivery and dashboard access are not validated by this package.
