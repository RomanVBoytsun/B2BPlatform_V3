#!/usr/bin/env bash
# This file is intentionally mounted read-only and stored as a non-executable
# .sh file. The official PostgreSQL image sources non-executable init scripts.
# It runs only when the PostgreSQL data directory is initialized for the first time.

psql -v ON_ERROR_STOP=1 \
  --username "$POSTGRES_USER" \
  --dbname "$POSTGRES_DB" \
  --set=owner_password="$B2B_OWNER_DB_PASSWORD" \
  --set=tenant_demo_password="$B2B_TENANT_DEMO_DB_PASSWORD" \
  --set=keycloak_password="$KEYCLOAK_DB_PASSWORD" \
  --set=zabbix_password="$ZABBIX_DB_PASSWORD" <<'EOSQL'

SELECT format('CREATE ROLE %I LOGIN PASSWORD %L', 'b2b_owner', :'owner_password')
WHERE NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'b2b_owner')
\gexec

SELECT format('CREATE DATABASE %I OWNER %I', 'b2b_owner', 'b2b_owner')
WHERE NOT EXISTS (SELECT 1 FROM pg_database WHERE datname = 'b2b_owner')
\gexec

SELECT format('CREATE ROLE %I LOGIN PASSWORD %L', 'b2b_tenant_demo', :'tenant_demo_password')
WHERE NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'b2b_tenant_demo')
\gexec

SELECT format('CREATE DATABASE %I OWNER %I', 'b2b_tenant_demo', 'b2b_tenant_demo')
WHERE NOT EXISTS (SELECT 1 FROM pg_database WHERE datname = 'b2b_tenant_demo')
\gexec

SELECT format('CREATE ROLE %I LOGIN PASSWORD %L', 'keycloak', :'keycloak_password')
WHERE NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'keycloak')
\gexec

SELECT format('CREATE DATABASE %I OWNER %I', 'keycloak', 'keycloak')
WHERE NOT EXISTS (SELECT 1 FROM pg_database WHERE datname = 'keycloak')
\gexec

SELECT format('CREATE ROLE %I LOGIN PASSWORD %L', 'zabbix', :'zabbix_password')
WHERE NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'zabbix')
\gexec

SELECT format('CREATE DATABASE %I OWNER %I', 'zabbix', 'zabbix')
WHERE NOT EXISTS (SELECT 1 FROM pg_database WHERE datname = 'zabbix')
\gexec

EOSQL
