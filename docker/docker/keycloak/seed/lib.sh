#!/bin/bash

KCADM=/opt/keycloak/bin/kcadm.sh
KC_URL="${KC_URL}"
REALM="${KC_REALM}"
SEED_DIR="${SEED_DIR:-/seed}"

: "${KC_ADMIN_USERNAME:?KC_ADMIN_USERNAME is not set}"
: "${KC_ADMIN_PASSWORD:?KC_ADMIN_PASSWORD is not set}"

# Strip Windows line endings and surrounding spaces
trim() {
  echo "${1:-}" | tr -d '\r' | xargs
}

# Print the data lines of a CSV file: no header, no blank or # lines
csv_rows() {
  tail -n +2 "$1" | tr -d '\r' | grep -v -e '^[[:space:]]*$' -e '^[[:space:]]*#' || true
}

# Log in to Keycloak as the master admin and wait until the realm exists
kc_login() {
  local attempt=0
  until "$KCADM" config credentials --server "$KC_URL" --realm master \
        --user "$KC_ADMIN_USERNAME" --password "$KC_ADMIN_PASSWORD" >/dev/null 2>&1; do
    attempt=$((attempt + 1))
    if [ "$attempt" -ge 60 ]; then
      echo "Keycloak did not become ready at $KC_URL" >&2
      exit 1
    fi
    echo "Waiting for Keycloak at $KC_URL ..."
    sleep 3
  done

  attempt=0
  until "$KCADM" get "realms/$REALM" --fields realm >/dev/null 2>&1; do
    attempt=$((attempt + 1))
    if [ "$attempt" -ge 20 ]; then
      echo "Realm '$REALM' does not exist; check the realm import" >&2
      exit 1
    fi
    echo "Waiting for realm '$REALM' ..."
    sleep 3
  done
}
