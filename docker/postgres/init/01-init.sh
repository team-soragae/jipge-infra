#!/bin/bash
set -e

psql -v ON_ERROR_STOP=1 --username "$POSTGRES_USER" --dbname "$POSTGRES_DB" <<EOSQL
CREATE EXTENSION IF NOT EXISTS postgis;
CREATE EXTENSION IF NOT EXISTS vector;

CREATE ROLE jipge_back LOGIN PASSWORD '${JIPGE_BACK_DB_PASSWORD}';
CREATE ROLE jipge_ai   LOGIN PASSWORD '${JIPGE_AI_DB_PASSWORD}';

CREATE SCHEMA IF NOT EXISTS jipge_back AUTHORIZATION jipge_back;
CREATE SCHEMA IF NOT EXISTS jipge_ai   AUTHORIZATION jipge_ai;

ALTER ROLE jipge_back SET search_path = jipge_back, public;
ALTER ROLE jipge_ai   SET search_path = jipge_ai, public;
EOSQL