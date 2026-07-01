-- Runs once, on first init of the postgres volume, against POSTGRES_DB (`app`).
-- Enables the ParadeDB / pgvector extensions in the app database.
-- Idempotent: safe to re-run by hand on an existing volume.
CREATE EXTENSION IF NOT EXISTS vector;     -- pgvector: embeddings / similarity search
CREATE EXTENSION IF NOT EXISTS pg_search;  -- ParadeDB: BM25 full-text search
