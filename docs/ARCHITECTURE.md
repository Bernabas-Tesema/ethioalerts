# Architecture

EthioAlert is a modular domain-driven system for publishing verified public-safety alerts to people in Ethiopia. The API is organized by bounded context: each module owns its application services, domain rules, persistence adapters, HTTP handlers, and events. Modules communicate through explicit commands, queries, and domain events rather than direct database access.

## Modules

- **Identity and access** — users, sessions, JWTs, roles, permissions, devices, and FCM tokens.
- **Alerts** — alert drafting, review, publication, lifecycle, severity, multilingual content, and attachments.
- **Targeting** — geographic areas, administrative boundaries, saved audiences, and PostGIS queries.
- **Notifications** — queued FCM delivery, retries, delivery receipts, and Socket.IO fan-out.
- **Media** — safe upload, metadata, storage references, and download authorization.
- **Audit** — immutable activity records for sensitive and operational actions.
- **National ID integration (future)** — separately bounded integration adapter; disabled by default.

PostgreSQL with PostGIS is the source of truth. Redis provides queues, caching, rate-limit counters, and Socket.IO scaling support. The admin web app is the operational console; Flutter clients consume the REST API, FCM, and socket events.

## Alert publication flow

1. An authorized publisher creates a draft and selects severity, language variants, attachments, and a target.
2. The Alerts module validates the transition and persists the alert in one transaction with an `alert.published` outbox event.
3. A worker consumes that event, resolves its audience through Targeting, and creates notification jobs.
4. Notification workers send FCM messages in batches and publish realtime `alert:published` / `alert:updated` Socket.IO events to target rooms.
5. Delivery outcomes, failures, and operator actions are retained in Audit and delivery records.

The transactional outbox pattern prevents an alert from being marked published without a corresponding delivery task. Workers must be idempotent because jobs can be retried.

## GIS targeting

Targeting stores geometry using SRID 4326 and indexes it with GiST. An alert target can be a named administrative area, a polygon, a radius around a point, or a saved audience. Devices store only the minimum location precision and an update timestamp. PostGIS evaluates point-in-polygon and distance queries; the worker snapshots the resulting audience/job set at publish time for an auditable delivery record.

## FCM and Socket.IO

FCM is the durable wake-up channel, including background and offline devices. The FCM service-account credential belongs only to workers/API infrastructure and is never shipped to clients. Socket.IO delivers low-latency updates to authenticated clients subscribed to authorized region rooms. FCM remains the fallback when socket delivery is unavailable.

## Offline and low-data clients

Flutter clients cache the latest alerts, geometry summaries, and translations locally, then synchronize with cursor-based REST queries. List endpoints should support small, compressed payloads, sparse fields, pagination, ETags, and `since` cursors. Attachments are opt-in and resumable; critical alert text is included in FCM payloads where platform limits allow. Clients must render cached critical alerts without a network connection.

## Future National ID integration

National ID lookup is isolated behind a provider interface and guarded by `NATIONAL_ID_ENABLED=false` by default. A request requires explicit, versioned, purpose-specific consent; consent is recorded before any provider call. Store a salted keyed hash of an ID and the minimum verification result, never the raw identifier unless a legal retention rule explicitly requires it. Encrypt any necessary provider tokens, restrict access to dedicated roles, audit every lookup, define retention/deletion schedules, and fail closed when consent, configuration, or provider validation is absent. The provider implementation may be deployed independently so it can be disabled without affecting alert operations.
