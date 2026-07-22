# EthioAlert

**National Emergency Alert & Crisis Management Platform for Ethiopia**

EthioAlert delivers verified, real-time, location-based emergency alerts to citizens across Ethiopia. Citizens can receive alerts, report incidents, request SOS help, find nearby emergency resources, and access offline safety guidance — while government agencies, NGOs, and emergency services manage verification and distribution through a secure admin dashboard.

## Architecture

```
Flutter Mobile App  ──FCM──┐
Admin Dashboard (Next.js) ──┤
                           ▼
                    NGINX Reverse Proxy
                           ▼
                    NestJS API Gateway
        ┌──────────────────┼──────────────────┐
        │ Auth │ Users │ Alerts │ GIS │ Reports │
        │ Notifications │ SOS │ Verification │ Admin │ Analytics │
        └──────────────────┼──────────────────┘
                Redis + BullMQ + Socket.IO
                           ▼
                 PostgreSQL + PostGIS
```

## Monorepo layout

| Path | Description |
|------|-------------|
| `apps/api` | NestJS backend (modular DDD) |
| `apps/admin` | Next.js operations dashboard |
| `apps/mobile` | Flutter citizen mobile app |
| `infra/nginx` | Reverse proxy |
| `docs` | Architecture, deployment, security, testing, CI/CD |

## Quick start (Docker)

```bash
cp .env.example .env
docker compose up -d --build
```

| Service | URL |
|---------|-----|
| API | http://localhost:3000/api/v1 |
| Swagger | http://localhost:3000/docs |
| Admin | http://localhost:3001 |
| Health | http://localhost:3000/api/v1/health |
| via NGINX | http://localhost/ |

Seed the database (after API is healthy):

```bash
docker compose exec api npx prisma db seed
```

**Default admin**

- Email: `admin@ethioalert.gov.et`
- Password: `Admin@EthioAlert1!`

Change these credentials before any shared or production deployment.

## Local development (without full Compose)

### API

```bash
cd apps/api
cp ../../.env.example .env
# Point DATABASE_URL / REDIS_URL at local Postgres+PostGIS and Redis
npm install
npx prisma generate
npx prisma db push
npx prisma db seed
npm run start:dev
```

### Admin

```bash
cd apps/admin
npm install
npm run dev
```

### Mobile

```bash
cd apps/mobile
flutter create . --project-name ethio_alert
flutter pub get
flutter run --dart-define=API_BASE_URL=http://10.0.2.2:3000/api/v1
```

See `apps/mobile/README.md` for platform folder generation and permissions.

## Core capabilities

- Multi-role auth (JWT access + refresh, OTP, Google hook)
- Location-based alerts (national → kebele, radius, polygon-ready)
- Report moderation and verification badges
- SOS + safe check-in
- Nearby emergency resources (PostGIS-ready Haversine queries)
- FCM fan-out via BullMQ workers
- Socket.IO realtime events (`alert:new`, `sos:update`)
- Offline-oriented Flutter UX + low-data mode
- National ID linkage designed as opt-in, hashed, feature-flagged

## Documentation

- [Architecture](docs/ARCHITECTURE.md)
- [Deployment](docs/DEPLOYMENT.md)
- [Security](docs/SECURITY.md)
- [API Overview](docs/API.md)
- [Testing](docs/TESTING.md)
- [CI/CD](docs/CICD.md)

## License

Proprietary — intended for authorized Ethiopian emergency and humanitarian use.
