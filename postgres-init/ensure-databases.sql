-- Idempotent database bootstrap, run on EVERY start by the `postgres-init`
-- sidecar (see docker-compose.yml). Unlike files in ./initdb, this is NOT tied
-- to a fresh volume, so missing databases/roles are re-created on any start.
--
-- Postgres has no `CREATE DATABASE IF NOT EXISTS`, so we guard each statement
-- with a SELECT ... WHERE NOT EXISTS and hand the result to psql's \gexec.
-- Passed in via psql -v:  :app_db (POSTGRES_DB), :kc_pw (KEYCLOAK_DB_PASSWORD).

-- Application database.
SELECT format('CREATE DATABASE %I', :'app_db')
WHERE NOT EXISTS (SELECT FROM pg_database WHERE datname = :'app_db')\gexec

-- fds database.
SELECT 'CREATE DATABASE fds'
WHERE NOT EXISTS (SELECT FROM pg_database WHERE datname = 'fds')\gexec

-- seengeem database.
SELECT 'CREATE DATABASE seengeem'
WHERE NOT EXISTS (SELECT FROM pg_database WHERE datname = 'seengeem')\gexec

-- e-sport database (name has a hyphen, so the identifier is double-quoted).
SELECT 'CREATE DATABASE "e-sport"'
WHERE NOT EXISTS (SELECT FROM pg_database WHERE datname = 'e-sport')\gexec

-- epp database.
SELECT 'CREATE DATABASE epp'
WHERE NOT EXISTS (SELECT FROM pg_database WHERE datname = 'epp')\gexec

-- ssn database.
SELECT 'CREATE DATABASE ssn'
WHERE NOT EXISTS (SELECT FROM pg_database WHERE datname = 'ssn')\gexec

-- epp: `rag` schema (connect into the epp DB, then switch back to postgres).
\connect epp
CREATE SCHEMA IF NOT EXISTS rag;
\connect postgres

-- Keycloak: dedicated role + database inside the shared instance.
SELECT format('CREATE ROLE keycloak LOGIN PASSWORD %L', :'kc_pw')
WHERE NOT EXISTS (SELECT FROM pg_roles WHERE rolname = 'keycloak')\gexec

SELECT 'CREATE DATABASE keycloak OWNER keycloak'
WHERE NOT EXISTS (SELECT FROM pg_database WHERE datname = 'keycloak')\gexec
