#!/usr/bin/env bash
#
# Usage: ./start.sh [local|dev|uat] [compose command...]
#
#   ./start.sh              start local in the background
#   ./start.sh dev          start dev in the background
#   ./start.sh uat logs -f  follow the uat logs
#   ./start.sh dev down     stop dev
set -euo pipefail

cd "$(dirname "$0")"

ENVIRONMENT="${1:-local}"
shift || true

case "$ENVIRONMENT" in
  local|dev|uat) ;;
  *)
    echo "Unknown environment: $ENVIRONMENT" >&2
    echo "Usage: ./start.sh [local|dev|uat] [compose command...]" >&2
    exit 1
    ;;
esac

BASE_FILE_PATH="docker-compose.yaml"
OVERRIDE_FILE_PATH="docker-compose.$ENVIRONMENT.yaml"
ENV_FILE_PATH=".env.$ENVIRONMENT"

for file in "$BASE_FILE_PATH" "$OVERRIDE_FILE_PATH" "$ENV_FILE_PATH"; do
  if [ ! -f "$file" ]; then
    echo "Missing file for '$ENVIRONMENT': $PWD/$file" >&2
    exit 1
  fi
done

# Default to "up -d" when no compose command is given
if [ $# -eq 0 ]; then
  set -- up -d
fi

# Read by docker-compose.yaml, so keycloak-seed loads users.<environment>.csv
export STOCKFLOW_ENV="$ENVIRONMENT"

# Later files override earlier ones, so the base file comes first
exec docker compose \
  -f "$BASE_FILE_PATH" \
  -f "$OVERRIDE_FILE_PATH" \
  --env-file "$ENV_FILE_PATH" \
  "$@"
