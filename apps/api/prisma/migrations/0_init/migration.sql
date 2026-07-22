-- Apply before Prisma migrations in PostgreSQL/PostGIS environments.
CREATE EXTENSION IF NOT EXISTS postgis;
-- Prisma stores coordinates as Float for portable clients. For high-volume GIS:
-- ALTER TABLE emergency_resources ADD COLUMN location geography(Point,4326);
-- CREATE INDEX emergency_resources_location_gix ON emergency_resources USING GIST(location);
-- ALTER TABLE alerts ADD COLUMN center geography(Point,4326);
-- CREATE INDEX alerts_center_gix ON alerts USING GIST(center);
