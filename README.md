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
docker compose --profile db --profile ui up -d
```

Profiles: `db` · `search` · `ui` · `auth` · `storage` · `mail` · `broker`

All credentials, ports, and the default profile set live in `.env`. Edit there.

## Services & access

| Service            | Profile  | Connect / URL                          | Credentials (default)        |
|--------------------|----------|----------------------------------------|------------------------------|
| **Postgres**       | db       | `localhost:5432`                       | `dev` / `dev`, db `app`      |
| **MongoDB**        | db       | `localhost:27017`                      | `dev` / `dev`                |
| **Redis**          | db       | `localhost:6379`                       | password `dev`               |
| **Typesense**      | search   | `http://localhost:8108`                | API key `devkey`             |
| **Typesense UI**   | search,ui| http://localhost:3001                  | point it at host `typesense`, port `8108`, key `devkey` |
| **pgAdmin**        | ui       | http://localhost:5050                  | `admin@admin.com` / `admin`  |
| **RedisInsight**   | ui       | http://localhost:5540                  | add db `redis:6379`, pass `dev` |
| **Mongo Express**  | ui       | http://localhost:8081                  | no auth                      |
| **Keycloak**       | auth     | http://localhost:8080                  | `admin` / `admin`            |
| **MinIO (S3)**     | storage  | API `localhost:9000`, UI http://localhost:9001 | `minioadmin` / `minioadmin` |
| **Mailpit**        | mail     | SMTP `localhost:1025`, UI http://localhost:8025 | no auth             |
| **RabbitMQ**       | broker   | AMQP `localhost:5672`, UI http://localhost:15672 | `dev` / `dev`       |
| **Redpanda (Kafka)** | broker | bootstrap `localhost:19092`            | no auth                      |
| **Redpanda Console** | broker,ui | http://localhost:8085               | no auth                      |

### Connecting from your app

From your app running **on the host**, use `localhost:<port>` above.
From **another container** on this stack's network, use the service name as host
(e.g. `postgres:5432`, `redis:6379`, `typesense:8108`, `redpanda:9092`).

## Notes

- **Redpanda** is a drop-in Kafka API replacement — any Kafka client works against
  `localhost:19092`. Lighter than Confluent Kafka (no ZooKeeper/KRaft setup).
- **Keycloak** has its own dedicated Postgres (`keycloak-db`) so wiping app data
  doesn't nuke your realms/users. It's internal-only (no host port).
- Data persists in named Docker volumes across restarts. `down -v` clears them.
- These credentials are **dev-only**. Don't reuse this file anywhere public-facing.
