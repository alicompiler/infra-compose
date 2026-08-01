# Dev Infra

A single `docker-compose` stack with the backing services you need day-to-day:
databases, search, auth, object storage, mail testing, message brokers, and web UIs for each.

## Quick start

```bash
docker compose up -d        # start the default set (see COMPOSE_PROFILES in .env)
docker compose ps           # see what's running
docker compose logs -f keycloak   # tail a service
docker compose down         # stop, keep data
docker compose down -v      # stop, WIPE all data (volumes)
```

Start only what you need with profiles:

```bash
docker compose --profile all up -d        # everything
docker compose --profile fds up -d        # only postgres
docker compose --profile seengeem up -d   # postgres + minio
docker compose --profile e-sport up -d    # only postgres
docker compose --profile epp up -d        # postgres + keycloak
docker compose --profile ssn up -d        # postgres + minio
```

Profiles: `all` (all services) · `fds` (only postgres) · `seengeem` (postgres + minio) · `e-sport` (only postgres) · `epp` (postgres + keycloak) · `ssn` (postgres + minio)

All credentials, ports, and the default profile set live in `.env`. Edit there.

## Services & access

| Service            | Profile  | Connect / URL                          | Credentials (default)        |
|--------------------|----------|----------------------------------------|------------------------------|
| **Postgres** (ParadeDB) | all, fds, seengeem, e-sport, epp, ssn | `localhost:5432` | `dev` / `dev`, db `app`      |
| **MongoDB**        | all      | `localhost:27017`                      | `dev` / `dev`                |
| **Redis**          | all      | `localhost:6379`                       | password `dev`               |
| **Typesense**      | all      | `http://localhost:8108`                | API key `devkey`             |
| **Typesense UI**   | all      | http://localhost:3001                  | point it at host `typesense`, port `8108`, key `devkey` |
| **pgAdmin**        | all      | http://localhost:5050                  | `admin@admin.com` / `admin`  |
| **RedisInsight**   | all      | http://localhost:5540                  | add db `redis:6379`, pass `dev` |
| **Mongo Express**  | all      | http://localhost:8081                  | no auth                      |
| **Keycloak**       | all, epp | http://localhost:8080                  | `admin` / `admin`            |
| **MinIO (S3)**     | all, seengeem, ssn | API `localhost:9000`, UI http://localhost:9001 | `minioadmin` / `minioadmin` |
| **Mailpit**        | all      | SMTP `localhost:1025`, UI http://localhost:8025 | no auth             |
| **RabbitMQ**       | all      | AMQP `localhost:5672`, UI http://localhost:15672 | `dev` / `dev`       |
| **Redpanda (Kafka)** | all    | bootstrap `localhost:19092`            | no auth                      |
| **Redpanda Console** | all    | http://localhost:8085                  | no auth                      |

### Connecting from your app

From your app running **on the host**, use `localhost:<port>` above.
From **another container** on this stack's network, use the service name as host
(e.g. `postgres:5432`, `redis:6379`, `typesense:8108`, `redpanda:9092`).

## Notes

- **Postgres** runs the [ParadeDB](https://www.paradedb.com/) image (Postgres 18 +
  bundled extensions). `pgvector` (`vector`) and `pg_search` (BM25 full-text) are
  enabled in the `app` DB by `initdb/20-extensions.sql` on first volume init. To
  enable them in another database: `CREATE EXTENSION vector; CREATE EXTENSION pg_search;`.
- **Redpanda** is a drop-in Kafka API replacement — any Kafka client works against
  `localhost:19092`. Lighter than Confluent Kafka (no ZooKeeper/KRaft setup).
- **Keycloak** uses the shared `postgres` instance, in its own `keycloak`
  database. Realms/users live in that DB, so `down -v` (which wipes the shared
  volume) clears them too.
- **Database provisioning** happens in two places:
  - `initdb/*` runs **once**, only on a fresh postgres volume (e.g.
    `20-extensions.sql` enables the ParadeDB extensions in the `app` DB).
  - The `postgres-init` sidecar runs `postgres-init/ensure-databases.sql` on
    **every** `up`: it waits for postgres to be healthy, then creates any missing
    databases/roles (the `app` DB and the `keycloak` DB + role) idempotently via
    `CREATE ... WHERE NOT EXISTS`. This means an existing volume self-heals — no
    manual DB creation needed. Add new databases by editing that SQL file.
- Data persists in named Docker volumes across restarts. `down -v` clears them.
- These credentials are **dev-only**. Don't reuse this file anywhere public-facing.
