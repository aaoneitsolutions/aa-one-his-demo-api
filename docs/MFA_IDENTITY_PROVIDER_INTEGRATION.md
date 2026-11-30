# MFA Identity Provider Integration

AA ONE HIS v1.4 accepts only short-lived Ed25519-signed JWT assertions from a separately approved MFA identity provider. This is not an OIDC discovery implementation and is not a claim of compatibility with any named vendor.

## Required configuration

- `MFA_IDP_PUBLIC_KEY_PEM`: trusted Ed25519 public key in PEM form
- `MFA_IDP_ISSUER`: exact required `iss`
- `MFA_IDP_AUDIENCE`: exact required `aud`
- `MFA_SESSION_MINUTES`: step-up lifetime, constrained to 5–60 minutes

## Bound flow

1. An active password session requests `/auth/mfa/challenge`.
2. The server returns a random challenge and stores only its SHA-256 hash for five minutes.
3. The approved provider authenticates the same user and signs a JWT containing `iss`, `aud`, `sub` (AA ONE user UUID), unique `jti`, `challenge`, integer `iat`, short `exp`, and `acr` 1 or 2.
4. `/auth/mfa/step-up` verifies EdDSA signature and exact claims, binds `sub` to the active session, atomically consumes the challenge, rejects replayed `jti`, and elevates the session only until the configured MFA expiry or earlier session expiry.
5. Privileged guards treat expired MFA as level 0.

The provider integration must be tested for key rotation, clock skew, challenge substitution, replay, subject mismatch, wrong issuer/audience, revoked authenticator, recovery and provider outage. Private keys must never enter AA ONE source control or the HIS database.
