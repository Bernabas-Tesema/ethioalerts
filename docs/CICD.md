# CI/CD

GitHub Actions should treat pull requests, staging, and production as separate trust boundaries. Pin actions by commit SHA where organizational policy requires it, use least-privilege workflow permissions, protect environments with approvals, and keep deployment credentials in GitHub Environments or an external secret manager.

## Pull request workflow

Run in parallel where practical:

1. Install locked dependencies with `npm ci`.
2. Run formatting and lint checks for API and admin.
3. Run API unit/integration tests and admin tests.
4. Build the admin application.
5. Build Docker images to verify Dockerfiles and build contexts.
6. Upload test results and coverage as artifacts.

Use path filters to avoid unnecessary work, but ensure shared package changes trigger all affected applications. Add dependency caching keyed by each lockfile.

## Staging deployment

On merge to the staging branch, build immutable images tagged with the commit SHA, push them to a registry, deploy with staging-only secrets, and run `prisma migrate deploy` once as a controlled release step. Run smoke tests for health, login, a read-only alert query, and worker queue connectivity. Use a distinct Postgres database, Redis instance, Firebase project, and public hostname.

## Production deployment

Promote the exact tested image digest from staging; do not rebuild from a branch. Require environment approval, create a database backup, run compatible migrations once, deploy API/admin/workers, then verify health and key alert paths. Use rolling or blue/green deployment according to infrastructure capability. Maintain tested rollback instructions; database migrations should be backward compatible until all application replicas are updated.

## Recommended safeguards

- Scan dependencies and container images; fail on policy-defined critical findings.
- Run secret scanning and prevent credentials from entering source or logs.
- Generate an SBOM and record image digests for releases.
- Restrict production workflow access and require protected branches.
- Notify operators on failed deploys and retain logs/artifacts long enough for investigation.
