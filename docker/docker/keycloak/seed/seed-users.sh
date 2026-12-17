#!/bin/bash

set -euo pipefail

source "$(dirname "$0")/lib.sh"

: "${STOCKFLOW_ENV:?STOCKFLOW_ENV is not set}"
: "${STOCKFLOW_USER_DEFAULT_PASSWORD:?STOCKFLOW_USER_DEFAULT_PASSWORD is not set}"

USERS_FILE="$SEED_DIR/users.$STOCKFLOW_ENV.csv"

if [ ! -f "$USERS_FILE" ]; then
  echo "No users file at $USERS_FILE; skipping users."
  echo "Copy users.example.csv to users.$STOCKFLOW_ENV.csv and fill it in."
  exit 0
fi

kc_login

created=0
skipped=0

while IFS=, read -r username first_name last_name email roles || [ -n "${username:-}" ]; do
  username="$(trim "$username")"
  first_name="$(trim "$first_name")"
  last_name="$(trim "$last_name")"
  email="$(trim "$email")"
  roles="$(trim "$roles")"
  [ -z "$username" ] && continue

  existing_id="$("$KCADM" get users -r "$REALM" -q username="$username" -q exact=true \
    --fields id --format csv --noquotes)"
  if [ -n "$existing_id" ]; then
    echo "user    $username (already exists, skipped)"
    skipped=$((skipped + 1))
    continue
  fi

  create_args=(-s username="$username" -s enabled=true)
  [ -n "$first_name" ] && create_args+=(-s firstName="$first_name")
  [ -n "$last_name" ]  && create_args+=(-s lastName="$last_name")
  [ -n "$email" ]      && create_args+=(-s email="$email" -s emailVerified=true)

  "$KCADM" create users -r "$REALM" "${create_args[@]}" >/dev/null
  "$KCADM" set-password -r "$REALM" --username "$username" --new-password "$STOCKFLOW_USER_DEFAULT_PASSWORD"

  IFS=';' read -r -a role_list <<< "$roles"
  for role in "${role_list[@]}"; do
    role="$(trim "$role")"
    [ -n "$role" ] && "$KCADM" add-roles -r "$REALM" --uusername "$username" --rolename "$role"
  done

  echo "user    $username (created${roles:+, roles: $roles})"
  created=$((created + 1))
done < <(csv_rows "$USERS_FILE")

echo "Users: $created created, $skipped skipped."
