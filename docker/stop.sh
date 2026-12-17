#!/usr/bin/env bash
#
# Usage: ./stop.sh [local|dev|uat]
# Stops the containers and DELETES the PostgreSQL data.
set -euo pipefail

cd "$(dirname "$0")"

ENVIRONMENT="${1:-local}"

echo "Stopping containers ($ENVIRONMENT)"
./start.sh "$ENVIRONMENT" down

echo "Removing data"
rm -rf ./data/postgresql

echo "Containers stopped and data removed"