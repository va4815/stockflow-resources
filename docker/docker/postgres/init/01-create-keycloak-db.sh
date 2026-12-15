#!/bin/bash
set -euo pipefail

psql -v ON_ERROR_STOP=1 \
  --username "$POSTGRES_USER" \
  --dbname "$POSTGRES_DB" \
  -v kc_db="$KC_DB" \
  -v kc_user="$KC_DB_USERNAME" \
  -v kc_password="$KC_DB_PASSWORD" <<'EOSQL'

-- Create a dedicated Keycloak database user
SELECT format(
    'CREATE ROLE %I LOGIN PASSWORD %L',
    :'kc_user',
    :'kc_password'
)
WHERE NOT EXISTS (
    SELECT FROM pg_roles WHERE rolname = :'kc_user'
) \gexec

-- Create a dedicated Keycloak database
SELECT format(
    'CREATE DATABASE %I OWNER %I',
    :'kc_db',
    :'kc_user'
)
WHERE NOT EXISTS (
    SELECT FROM pg_database WHERE datname = :'kc_db'
) \gexec

EOSQL