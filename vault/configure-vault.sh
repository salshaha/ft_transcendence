#!/bin/sh
set -eu

export VAULT_ADDR="http://127.0.0.1:8200"
RECOVERY_DIR="/vault/recovery"
RECOVERY_FILE="${RECOVERY_DIR}/vault-recovery.json"
LEGACY_INIT_FILE="/vault/credentials/vault-init.json"
PG_CRED_DIR="/vault/postgres-credentials"
PG_PASS_FILE="${PG_CRED_DIR}/postgres-password"
LEGACY_PG_PASS_FILE="/vault/credentials/postgres-password"
ROLE_ID_FILE="/vault/credentials/backend-role-id"
SECRET_ID_FILE="/vault/credentials/backend-secret-id"

fail() {
  echo "Vault setup error: $1" >&2
  exit 1
}

wait_for_vault() {
  attempt=0
  while [ "$attempt" -lt 30 ]; do
    set +e
    status_json=$(vault status -format=json 2>/dev/null)
    status_rc=$?
    set -e
    if [ "$status_rc" -eq 0 ] || [ "$status_rc" -eq 2 ]; then
      return 0
    fi
    attempt=$((attempt + 1))
    sleep 1
  done
  fail "Vault did not become reachable at ${VAULT_ADDR}."
}

validate_recovery_file() {
  [ -s "$RECOVERY_FILE" ] || fail "Recovery material is missing. Restore the original three unseal shares; Vault was not initialized or reset."
  [ ! -L "$RECOVERY_FILE" ] || fail "Recovery material path is a symlink; refusing to follow it."

  key_count=$(tr ',' '\n' < "$RECOVERY_FILE" | awk '
    /"unseal_keys_b64"[[:space:]]*:/ { in_array=1 }
    in_array {
      line=$0
      sub(/.*"unseal_keys_b64"[[:space:]]*:[[:space:]]*\[?/, "", line)
      if (match(line, /"[^"]+"/)) count++
      if ($0 ~ /\]/) exit
    }
    END { print count+0 }
  ')
  [ "$key_count" -ge 3 ] || fail "Recovery material does not contain three unseal shares; refusing to continue."
  root_token=$(sed -n 's/.*"root_token"[[:space:]]*:[[:space:]]*"\([^"]*\)".*/\1/p' "$RECOVERY_FILE" | head -n 1)
  [ -n "$root_token" ] || fail "Recovery material has no initial root token; refusing to continue."
}

mkdir -p "$RECOVERY_DIR" "$PG_CRED_DIR"
umask 077

wait_for_vault
if printf '%s' "$status_json" | grep -q '"initialized"[[:space:]]*:[[:space:]]*false'; then
  if [ -e "$RECOVERY_FILE" ] || [ -L "$RECOVERY_FILE" ] || [ -e "$LEGACY_INIT_FILE" ]; then
    fail "Vault reports uninitialized but recovery material already exists. Refusing to initialize or overwrite it; inspect the Vault storage and recovery files."
  fi

  init_tmp="${RECOVERY_DIR}/.vault-init.$$"
  trap 'rm -f -- "$init_tmp"' EXIT HUP INT TERM
  vault operator init -key-shares=5 -key-threshold=3 -format=json > "$init_tmp" ||
    fail "Vault initialization failed; no existing data or recovery file was changed."
  chmod 600 "$init_tmp"
  ln "$init_tmp" "$RECOVERY_FILE" ||
    fail "Recovery material appeared during initialization; refusing to overwrite it."
  rm -f -- "$init_tmp"
  [ -s "$RECOVERY_FILE" ] || fail "Could not persist new recovery material outside the repository."
  trap - EXIT HUP INT TERM
  fresh_init=1
  wait_for_vault
else
  fresh_init=0
fi

if [ "$fresh_init" -eq 0 ] && [ ! -s "$RECOVERY_FILE" ] && [ -s "$LEGACY_INIT_FILE" ]; then
  import_tmp="${RECOVERY_DIR}/.vault-recovery-import.$$"
  trap 'rm -f -- "$import_tmp"' EXIT HUP INT TERM
  cp "$LEGACY_INIT_FILE" "$import_tmp"
  chmod 600 "$import_tmp"
  if [ -e "$RECOVERY_FILE" ] || [ -L "$RECOVERY_FILE" ]; then
    fail "Recovery material appeared during migration; refusing to overwrite it."
  fi
  ln "$import_tmp" "$RECOVERY_FILE" ||
    fail "Could not preserve existing recovery material without overwriting it."
  rm -f -- "$import_tmp"
  trap - EXIT HUP INT TERM
fi

if [ "$status_rc" -eq 2 ]; then
  validate_recovery_file
  key_index=0
  while IFS= read -r key; do
    [ -n "$key" ] || continue
    vault operator unseal "$key" >/dev/null 2>&1 ||
      fail "An existing unseal share was rejected. Restore the correct original shares; Vault remains untouched apart from unseal progress."
    key_index=$((key_index + 1))
    status_json=$(vault status -format=json 2>/dev/null) ||
      status_rc=$?
    if ! printf '%s' "$status_json" | grep -q '"sealed"[[:space:]]*:[[:space:]]*true'; then
      break
    fi
    [ "$key_index" -lt 3 ] || break
  done <<EOF
$(tr ',' '\n' < "$RECOVERY_FILE" | awk '
  /"unseal_keys_b64"[[:space:]]*:/ { in_array=1 }
  in_array {
    line=$0
    sub(/.*"unseal_keys_b64"[[:space:]]*:[[:space:]]*\[?/, "", line)
    if (match(line, /"[^"]+"/)) print substr(line, RSTART + 1, RLENGTH - 2)
    if ($0 ~ /\]/) exit
  }
' | head -n 3)
EOF
  if printf '%s' "$status_json" | grep -q '"sealed"[[:space:]]*:[[:space:]]*true'; then
    fail "Vault is still sealed after three shares. The recovery material is invalid or does not match this Vault; no reset was attempted."
  fi
elif [ "$fresh_init" -eq 0 ]; then
  validate_recovery_file
fi

root_token=$(sed -n 's/.*"root_token"[[:space:]]*:[[:space:]]*"\([^"]*\)".*/\1/p' "$RECOVERY_FILE" | head -n 1)
export VAULT_TOKEN="$root_token"

if [ ! -s "$PG_PASS_FILE" ]; then
  if [ -s "$LEGACY_PG_PASS_FILE" ]; then
    cp "$LEGACY_PG_PASS_FILE" "$PG_PASS_FILE"
  elif [ -f /vault/postgres-data/PG_VERSION ]; then
    fail "The PostgreSQL data volume exists but its password file is missing. Restore the matching existing password; no replacement was generated."
  else
    head -c 24 /dev/urandom | base64 | tr '+/' '-_' | tr -d '=\r\n' > "$PG_PASS_FILE"
  fi
  chmod 600 "$PG_PASS_FILE"
fi
pg_password=$(tr -d '\r\n' < "$PG_PASS_FILE")
[ -n "$pg_password" ] || fail "The PostgreSQL password file is empty."

if ! vault secrets list -format=json | grep -q '"secret/"'; then
  vault secrets enable -path=secret kv-v2 >/dev/null
fi
vault policy write ft-transcendence-backend /vault/policies/backend.hcl >/dev/null
if ! vault auth list -format=json | grep -q '"approle/"'; then
  vault auth enable approle >/dev/null
fi
vault write auth/approle/role/ft-transcendence-backend \
  token_policies=ft-transcendence-backend \
  token_no_default_policy=true \
  token_type=service \
  token_ttl=15m \
  token_max_ttl=1h \
  token_num_uses=0 \
  secret_id_ttl=720h \
  secret_id_num_uses=0 >/dev/null

if ! vault kv get -mount=secret ft-transcendence/backend >/dev/null 2>&1; then
  secret_key=$(head -c 36 /dev/urandom | base64 | tr '+/' '-_' | tr -d '=\r\n')
  secret_tmp="/tmp/backend-secret.$$"
  trap 'rm -f -- "$secret_tmp"' EXIT HUP INT TERM
  printf '{"SECRET_KEY":"%s","POSTGRES_DB":"%s","POSTGRES_USER":"%s","POSTGRES_PASSWORD":"%s"}\n' \
    "$secret_key" "${POSTGRES_DB:-team_platform}" "${POSTGRES_USER:-postgres}" "$pg_password" > "$secret_tmp"
  chmod 600 "$secret_tmp"
  vault kv put -mount=secret ft-transcendence/backend "@${secret_tmp}" >/dev/null
  rm -f -- "$secret_tmp"
  trap - EXIT HUP INT TERM
fi

vault kv get -field=SECRET_KEY -mount=secret ft-transcendence/backend >/dev/null ||
  fail "The Vault backend secret is missing SECRET_KEY."
stored_db=$(vault kv get -field=POSTGRES_DB -mount=secret ft-transcendence/backend)
stored_user=$(vault kv get -field=POSTGRES_USER -mount=secret ft-transcendence/backend)
stored_password=$(vault kv get -field=POSTGRES_PASSWORD -mount=secret ft-transcendence/backend)
[ "$stored_db" = "${POSTGRES_DB:-team_platform}" ] ||
  fail "The Vault PostgreSQL database name does not match .env; no stored secret was overwritten."
[ "$stored_user" = "${POSTGRES_USER:-postgres}" ] ||
  fail "The Vault PostgreSQL user does not match .env; no stored secret was overwritten."
[ "$stored_password" = "$pg_password" ] ||
  fail "The Vault and PostgreSQL password files do not match; no stored secret was overwritten."

if [ ! -s "$ROLE_ID_FILE" ] || [ ! -s "$SECRET_ID_FILE" ]; then
  role_id=$(vault read -field=role_id auth/approle/role/ft-transcendence-backend/role-id)
  secret_id=$(vault write -f -field=secret_id auth/approle/role/ft-transcendence-backend/secret-id)
  printf '%s\n' "$role_id" > "$ROLE_ID_FILE"
  printf '%s\n' "$secret_id" > "$SECRET_ID_FILE"
  chown "${VAULT_AGENT_UID:-1000}:${VAULT_AGENT_GID:-1000}" "$ROLE_ID_FILE" "$SECRET_ID_FILE"
  chmod 600 "$ROLE_ID_FILE" "$SECRET_ID_FILE"
fi

unset VAULT_TOKEN root_token pg_password stored_password secret_key
echo "Vault is unsealed, configured, and the required application secret is available."
