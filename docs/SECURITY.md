# Security

## Authentication and sessions

The API uses short-lived signed JWT access tokens and rotating refresh tokens. Access tokens use `JWT_ACCESS_SECRET`; refresh tokens use a distinct secret and are stored/revoked server-side by session/device. Validate issuer, audience, expiry, signature, and token type on every request. Hash passwords with bcrypt using the configured work factor and never log credentials, tokens, OTPs, or authorization headers.

## RBAC

| Role | Alerts | Targeting | Users | Audit |
|---|---|---|---|---|
| Public client | Read published, eligible alerts | Read own applicable targets | Manage own profile/devices | None |
| Publisher | Create/edit drafts; request publish | Select permitted targets | None | Read own actions |
| Reviewer | Approve/reject and publish | Validate targets | None | Read alert history |
| Administrator | Full operational management | Manage boundaries/audiences | Manage roles and accounts | Read all |
| Auditor | Read-only published/operational data | Read-only | Read-only | Read all |

Enforce permissions on the server for every action; UI visibility is not authorization. Scope publisher and reviewer access by jurisdiction where required.

## Abuse controls

Apply rate limits by IP, account, device, and route. Use stricter limits for login, OTP verification, token refresh, upload, search, and National ID actions. Return generic authentication errors, add progressive backoff/temporary locks for repeated failures, cap request and upload sizes, and validate pagination bounds. Place DDoS/WAF controls at the edge.

## PII and National ID

Collect only data needed to deliver alerts and operate the service. Separate identity data from alert/location records where practical, encrypt sensitive data at rest and in transit, and set explicit retention/deletion policies. National ID integration remains off unless `NATIONAL_ID_ENABLED=true`; each lookup must have explicit versioned consent, a declared purpose, authorized staff, and an audit record. Store a salted keyed hash rather than raw ID values, minimize provider responses, deny requests lacking consent, and support consent withdrawal where law permits.

## Upload security

Accept an allowlist of MIME types verified by content inspection, not filename alone. Generate server-side object names, reject path traversal, scan uploads for malware, enforce the 25 MB limit, strip unsafe metadata where appropriate, and store uploads outside executable web roots. Require authorization for retrieval and prefer time-limited signed download URLs.

## Audit and monitoring

Record authentication events, role changes, alert lifecycle actions, target changes, exports, consent events, and National ID access with actor, time, request/correlation ID, outcome, and immutable relevant metadata. Keep audit writes separate from ordinary logs, limit their read access, redact PII, protect retention integrity, and alert on privilege changes, unusual publication volume, and authentication abuse.
