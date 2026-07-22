# API

All HTTP endpoints are versioned under `/api/v1`, accept and return JSON unless an upload is specified, and use `Authorization: Bearer <access-token>` when authentication is required. Responses should consistently return a correlation ID and structured error code. The exact request and response schemas are owned by the API implementation/OpenAPI document; this catalogue establishes the route surface.

## Health

- `GET /health` — liveness/readiness health check.

## Authentication and identity

- `POST /auth/register` — register a user.
- `POST /auth/login` — authenticate and issue a session.
- `POST /auth/refresh` — rotate a refresh token.
- `POST /auth/logout` — revoke the current session.
- `POST /auth/otp/request` — request a one-time verification code.
- `POST /auth/otp/verify` — verify a one-time code.
- `GET /users/me` — retrieve the caller profile.
- `PATCH /users/me` — update the caller profile.
- `POST /devices` — register or refresh a client/FCM device token.
- `DELETE /devices/:deviceId` — unregister a device.

## Alerts

- `GET /alerts` — list published alerts; supports cursor, severity, language, and target filters.
- `POST /alerts` — create a draft.
- `GET /alerts/:alertId` — read an alert.
- `PATCH /alerts/:alertId` — update an editable draft.
- `DELETE /alerts/:alertId` — withdraw/delete an eligible draft.
- `POST /alerts/:alertId/submit` — submit for review.
- `POST /alerts/:alertId/approve` — approve a submitted alert.
- `POST /alerts/:alertId/reject` — reject with a reason.
- `POST /alerts/:alertId/publish` — publish an approved alert.
- `POST /alerts/:alertId/cancel` — cancel a published alert.
- `GET /alerts/:alertId/deliveries` — delivery summary and failures for authorized operators.

## Targeting and GIS

- `GET /areas` — list administrative/geographic areas.
- `POST /areas` — create a managed area.
- `GET /areas/:areaId` — retrieve area geometry and metadata.
- `PATCH /areas/:areaId` — update an area.
- `DELETE /areas/:areaId` — retire an area.
- `POST /targets/resolve` — preview audience/geometry resolution without publishing.
- `GET /targets/nearby` — retrieve alerts/areas applicable to a point, subject to authorization.

## Media

- `POST /uploads` — multipart upload; validates type and size.
- `GET /uploads/:uploadId` — retrieve authorized metadata/download redirect.
- `DELETE /uploads/:uploadId` — remove an eligible upload.

## Administration and audit

- `GET /admin/users` — list users.
- `PATCH /admin/users/:userId/roles` — change roles.
- `GET /audit-events` — query audit events using constrained filters.
- `GET /metrics/alerts` — alert and delivery aggregates for authorized administrators.

## Future National ID

- `POST /national-id/consents` — record explicit purpose-bound consent.
- `POST /national-id/verify` — perform a consent-checked verification.

These routes return `404`/`503` while the feature flag is disabled rather than exposing integration behavior.

## Socket.IO events

Clients authenticate during the handshake and only join server-authorized rooms.

- `alert:published` — a new alert is available for a subscribed target.
- `alert:updated` — an alert’s text, severity, or state changed.
- `alert:cancelled` — a previously published alert is cancelled.
- `delivery:status` — optional status update for the current client/device.
- `subscription:updated` — server confirms changed target subscriptions.
- `error` — structured, non-sensitive realtime error.

Clients emit `subscription:sync` to synchronize device subscription preferences and `alert:acknowledge` to record local acknowledgement when that product feature is enabled.
