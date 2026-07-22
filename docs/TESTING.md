# Testing

## Test pyramid

Run fast unit tests for domain policies, value objects, authorization guards, validation, geometry adapters, notification payload builders, and retry/idempotency behavior. Mock external boundaries only; do not mock the domain logic being tested.

Run integration tests against disposable PostgreSQL/PostGIS and Redis instances. Cover Prisma migrations, repository queries, spatial indexes and point/polygon behavior, outbox delivery, queue retries, FCM adapter failure handling, and Socket.IO room authorization.

Run end-to-end tests against the deployed HTTP API with real authentication flow, RBAC boundaries, draft-to-publish lifecycle, target resolution, upload validation, audit records, and a worker-consumed notification job. Seed deterministic regions/devices and clean state between tests.

## Flutter

Use widget tests for alert lists, severity presentation, localization, offline banners, cached alert rendering, and consent flows. Use integration tests on Android and iOS for login, FCM token registration, deep links, background-notification handling, local cache synchronization, and recovery from no/limited connectivity. Mock platform channels in widget tests and use a Firebase test project for device-level tests.

## Fan-out and load

Load-test publishing separately from reading. Model representative target sizes, payload languages, active Socket.IO connections, FCM batch limits, retries, and Redis queue backlogs. Measure time from publication to queued, queued to FCM accepted, socket latency, database CPU/slow spatial queries, worker memory, and error rate. Test graceful degradation: queue backpressure must delay non-critical work without dropping a critical alert.

Start with tools such as k6 or Artillery and a non-production Firebase project. Never use real citizen device tokens for load tests. Define capacity and service-level objectives before launch, then repeat tests after changes to targeting, queues, or notification payloads.

## CI expectations

Every pull request should run formatting, static analysis, unit tests, API integration tests where services are available, admin build, and a Docker image build. Require migration review for schema changes and run end-to-end smoke tests in staging before production deployment.
