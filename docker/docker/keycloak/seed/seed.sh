#!/bin/bash

set -euo pipefail

SEED_SCRIPTS="$(dirname "$0")"

echo "Seeding roles"
bash "$SEED_SCRIPTS/seed-roles.sh"

echo "Seeding users"
bash "$SEED_SCRIPTS/seed-users.sh"

echo "Seeding finished"
