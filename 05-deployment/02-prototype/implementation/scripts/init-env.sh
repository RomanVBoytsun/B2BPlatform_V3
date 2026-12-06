#!/usr/bin/env bash
set -euo pipefail
umask 077

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_DIR="$(cd -- "$SCRIPT_DIR/.." && pwd)"
ENV_EXAMPLE="$PROJECT_DIR/.env.example"
ENV_FILE="$PROJECT_DIR/.env"

if [[ -e "$ENV_FILE" ]]; then
  echo "Refusing to overwrite existing .env. Back it up and remove it explicitly if you really want to regenerate secrets." >&2
  exit 1
fi

if ! command -v openssl >/dev/null 2>&1; then
  echo "openssl is required. Install it with: sudo apt install openssl" >&2
  exit 1
fi

cp "$ENV_EXAMPLE" "$ENV_FILE"

generate_secret() {
  local key="$1"
  local value
  value="$(openssl rand -hex 32)"
  if [[ "$key" == "OPENSEARCH_INITIAL_ADMIN_PASSWORD" ]]; then
    # OpenSearch requires upper, lower, digit and special character classes.
    value="${value}Aa1!"
  fi
  sed -i "s|^${key}=__GENERATE__$|${key}=${value}|" "$ENV_FILE"
}

for key in \
  POSTGRES_SUPERUSER_PASSWORD \
  B2B_OWNER_DB_PASSWORD \
  B2B_TENANT_DEMO_DB_PASSWORD \
  KEYCLOAK_DB_PASSWORD \
  ZABBIX_DB_PASSWORD \
  RABBITMQ_DEFAULT_PASS \
  KEYCLOAK_ADMIN_PASSWORD \
  OPENSEARCH_INITIAL_ADMIN_PASSWORD
do
  generate_secret "$key"
done

chmod 600 "$ENV_FILE"
echo "Created $ENV_FILE with unique random secrets (mode 600)."
echo "Review SITE_ADDRESS, KEYCLOAK_HOSTNAME and ADMIN_ALLOWED_CIDRS before starting the stack."
