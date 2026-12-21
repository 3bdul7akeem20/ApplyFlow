# Deployment

Use the Compose file under `deploy/`. PostgreSQL and Redis stay on the Compose network. Migrations run once per startup/upgrade, the API and worker share private storage, and the scheduler should run as a single replica. Caddy forwards browser traffic to Nginx. Each installation needs distinct volumes and key material.

The example config binds HTTP to loopback. For a host deployment set the public origin, API URL, allowed origins, HTTPS domain, secure cookies and production environment consistently. Use the TLS Caddyfile and configure the intended public ports and DNS before opening access. Supply a real transactional delivery method, protect database and storage backups, and test restore together with the corresponding encryption key. Protect Redis, PostgreSQL and container management access.

Before an upgrade take an application-consistent backup and rehearse the migration on a restored copy. Inspect the migration exit status and API health, then verify a demo batch and queue processing. For rollback restore compatible application images, database, storage and secrets together. Document your deployment's retention, outbound provider access, recovery contacts and log access. Never publish backups, even for support.

## Upgrading Redis 7 to 8

Stop Beat and pause new submissions. Let active jobs finish, then stop the workers and all other writers. Stop Redis cleanly and back up the entire `redis_data` volume, including the append-only files in `appendonlydir`. Keep the original snapshot untouched. Follow the [Redis upgrade guide](https://redis.io/docs/latest/operate/oss_and_stack/install/upgrade/standalone/) and rehearse the upgrade on a copy with outbound delivery disabled.

Before resuming traffic, confirm Redis reports version 8, compare the queue contents with the pre-upgrade state and verify worker health. Restart a single Beat instance. If rollback is necessary, stop writers and restore the pre-upgrade snapshot to a separate volume for Redis 7. Reconcile any jobs processed since the snapshot before resuming delivery.
