#!/bin/bash

set -euo pipefail

source "$(dirname "$0")/lib.sh"

ROLES_FILE="$SEED_DIR/roles.csv"

if [ ! -f "$ROLES_FILE" ]; then
  echo "No roles file at $ROLES_FILE; skipping roles."
  exit 0
fi

kc_login

created=0
updated=0

while IFS=, read -r name description || [ -n "${name:-}" ]; do
  name="$(trim "$name")"
  description="$(trim "$description")"
  [ -z "$name" ] && continue

  if "$KCADM" get "roles/$name" -r "$REALM" --fields name >/dev/null 2>&1; then
    "$KCADM" update "roles/$name" -r "$REALM" -s description="$description"
    echo "role    $name (updated)"
    updated=$((updated + 1))
  else
    "$KCADM" create roles -r "$REALM" -s name="$name" -s description="$description" >/dev/null
    echo "role    $name (created)"
    created=$((created + 1))
  fi
done < <(csv_rows "$ROLES_FILE")

echo "Roles: $created created, $updated updated."
