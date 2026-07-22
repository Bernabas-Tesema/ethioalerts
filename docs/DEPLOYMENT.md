# Deployment

## Prerequisites

Install Docker Engine and the Compose plugin on a supported Linux host. Point DNS for the public domain to the host, provision a TLS certificate through a load balancer or certificate manager, and make persistent storage/backups available. Do not expose PostgreSQL or Redis publicly in production; remove their host port mappings or firewall them to private administration networks.

## Deploy with Compose

1. Clone the release and copy `.env.example` to `.env`.
2. Generate unique, high-entropy values for `POSTGRES_PASSWORD`, `JWT_ACCESS_SECRET`, and `JWT_REFRESH_SECRET`. Set `NODE_ENV=production`, the public `CORS_ORIGINS`, and `NEXT_PUBLIC_API_URL=https://alerts.example.gov.et/api/v1`.
3. Set the Firebase variables and mount the service-account JSON as a read-only Docker secret or protected host file. Never commit it or add it to an image.
4. Review image tags/build files and start the stack:

   ```sh
   docker compose --env-file .env up -d --build
   docker compose ps
   docker compose logs -f api worker nginx
   ```

   The API runs `prisma migrate deploy` before startup. Use this only for reviewed, forward-compatible migrations. Take a backup first.
5. Verify `GET /api/v1/health`, an authenticated admin login, a test FCM message, and a Socket.IO connection through NGINX.

## TLS and ingress

This repository’s NGINX container serves HTTP internally. Terminate TLS at a managed load balancer, reverse proxy, or a TLS-enabled NGINX configuration that mounts certificates and listens on 443. Redirect HTTP to HTTPS, enable HSTS only after HTTPS is fully working, preserve `X-Forwarded-Proto`, and restrict host/firewall access to ports 80 and 443. Set `CORS_ORIGINS` to exact trusted origins.

## Firebase Cloud Messaging

Create a Firebase project, enable Cloud Messaging, and create a least-privileged service account. Provide `FCM_PROJECT_ID`, `FCM_CLIENT_EMAIL`, and `FCM_PRIVATE_KEY`, or mount the JSON at `GOOGLE_APPLICATION_CREDENTIALS`. Use separate Firebase projects/credentials for staging and production. Rotate credentials when staff or access changes.

## PostGIS operations

The `postgis/postgis:16-3.4` image supplies PostGIS. Ensure migrations enable required extensions, for example `CREATE EXTENSION IF NOT EXISTS postgis;`, and create GiST indexes for geometry columns. Monitor database connections, disk capacity, autovacuum, slow spatial queries, and index growth.

## Scale workers

Keep one API service behind the reverse proxy and scale stateless workers according to queue depth and FCM throughput:

```sh
docker compose up -d --scale worker=4
```

Use Redis-backed queues with idempotent job handlers. For multiple API replicas, configure a Socket.IO Redis adapter and place a load balancer in front of the API.

## Back up and restore PostgreSQL

Run encrypted, off-host logical backups regularly:

```sh
docker compose exec -T postgres pg_dump -U "$POSTGRES_USER" -d "$POSTGRES_DB" -Fc > ethioalert-$(date +%F).dump
```

Test restores regularly in an isolated environment:

```sh
docker compose exec -T postgres createdb -U "$POSTGRES_USER" ethioalert_restore
docker compose exec -T postgres pg_restore -U "$POSTGRES_USER" -d ethioalert_restore --clean --if-exists < backup.dump
```

Define retention, verify backup integrity, protect encryption keys separately, and document recovery objectives.
