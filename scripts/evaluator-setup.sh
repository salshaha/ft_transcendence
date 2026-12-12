#!/usr/bin/env bash
set -Eeuo pipefail

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(cd -- "${SCRIPT_DIR}/.." && pwd)"
ENV_FILE="${PROJECT_ROOT}/.env"
COMPOSE_LOGS_ENABLED=0
MICROSOFT_SECRET_ADDED=0

cd "${PROJECT_ROOT}"

compose() {
  docker compose --env-file "${ENV_FILE}" "$@"
}

print_compose_logs() {
  if [[ "${COMPOSE_LOGS_ENABLED}" != "1" ]]; then
    return
  fi

  printf '\nRecent Compose logs (sensitive values redacted):\n' >&2
  compose logs --no-color --tail=60 postgres vault vault-init vault-agent backend frontend waf 2>&1 |
    sed -E \
      -e 's/("?[-[:alnum:]_]*(password|secret|token|role_id|credential)[-[:alnum:]_]*"?[[:space:]]*[:=][[:space:]]*"?)[^",[:space:]}]+/\1[REDACTED]/Ig' \
      -e 's#([[:alnum:]_]+://[^:/@[:space:]]+:)[^/@[:space:]]+@#\1[REDACTED]@#g' >&2 || true
}

fail() {
  printf 'ERROR: %s\n' "$1" >&2
  print_compose_logs
  exit 1
}

handle_error() {
  local status=$?
  local line=$1
  trap - ERR
  printf 'ERROR: Setup failed at script line %s (exit code %s).\n' "${line}" "${status}" >&2
  print_compose_logs
  exit "${status}"
}

handle_interrupt() {
  printf '\nSetup interrupted; any started services and persistent data were left in place.\n' >&2
  exit 130
}

trap 'handle_error "$LINENO"' ERR
trap handle_interrupt INT TERM

read_env_value() {
  local key=$1
  awk -v key="${key}" '
    /^[[:space:]]*#/ { next }
    {
      separator = index($0, "=")
      if (separator && substr($0, 1, separator - 1) == key) {
        value = substr($0, separator + 1)
        sub(/^[[:space:]]+/, "", value)
        sub(/[[:space:]]+$/, "", value)
        quote = substr(value, 1, 1)
        if ((quote == "\"" || quote == sprintf("%c", 39)) && substr(value, length(value), 1) == quote) {
          value = substr(value, 2, length(value) - 2)
        }
        print value
        exit
      }
    }
  ' "${ENV_FILE}"
}

check_required_files() {
  local file
  local required_files=(
    "scripts/generate-certs.sh"
    ".env.example"
    "docker-compose.yml"
    "be/Dockerfile"
    "be/requirements.txt"
    "be/migrations/env.py"
    "be/seed_demo.py"
    "fe/Dockerfile"
    "fe/package.json"
    "fe/package-lock.json"
    "vault/auto-unseal.sh"
    "vault/configure-vault.sh"
    "vault/agent.hcl"
    "vault/vault.hcl"
    "vault/policies/backend.hcl"
    "waf/modsecurity.env"
    "waf/nginx/default.conf.template"
    "waf/nginx/00-connection-map.conf.template"
    "waf/nginx/proxy-headers.conf.template"
    "waf/nginx/security-headers.conf.template"
    "waf/modsecurity-override.conf.template"
  )

  for file in "${required_files[@]}"; do
    if [[ ! -f "${PROJECT_ROOT}/${file}" ]]; then
      fail "Required project file is missing: ${file}"
    fi
  done
}

check_port_available() {
  local port=$1

  if compose ps --status running --services 2>/dev/null | grep -Fxq "waf"; then
    return
  fi

  if command -v ss >/dev/null 2>&1; then
    if ss -H -ltn "sport = :${port}" | grep -q .; then
      fail "TCP port ${port} is already in use. Change the corresponding WAF port in .env or stop the other service."
    fi
  elif command -v lsof >/dev/null 2>&1; then
    if lsof -nP -iTCP:"${port}" -sTCP:LISTEN >/dev/null 2>&1; then
      fail "TCP port ${port} is already in use. Change the corresponding WAF port in .env or stop the other service."
    fi
  else
    fail "Cannot verify TCP port availability: install ss (iproute2) or lsof, then rerun."
  fi
}

database_query() {
  local sql=$1
  compose exec -T postgres sh -eu -c \
    'psql -U "$POSTGRES_USER" -d "$POSTGRES_DB" -v ON_ERROR_STOP=1 -Atqc "$1"' \
    sh "${sql}"
}

configure_microsoft_secret() {
  local client_id secret_state secret="" replace="${EVALUATOR_MICROSOFT_REPLACE_SECRET:-0}"
  [[ "${replace}" == "0" || "${replace}" == "1" ]] ||
    fail "EVALUATOR_MICROSOFT_REPLACE_SECRET must be 0 or 1."
  client_id="${MICROSOFT_CLIENT_ID:-$(read_env_value MICROSOFT_CLIENT_ID)}"
  if [[ -z "${client_id}" ]]; then
    if [[ -n "${EVALUATOR_MICROSOFT_CLIENT_SECRET_FILE:-}" ]]; then
      fail "Set MICROSOFT_CLIENT_ID in .env before supplying a Microsoft client secret."
    fi
    return
  fi

  # Read and write only through Vault; never pass the secret as an argument.
  local vault_command='
    export VAULT_ADDR=http://127.0.0.1:8200
    VAULT_TOKEN=$(sed -n '\''s/.*"root_token"[[:space:]]*:[[:space:]]*"\([^"]*\)".*/\1/p'\'' /vault/recovery/vault-recovery.json | head -n 1)
    [ -n "$VAULT_TOKEN" ] || exit 1
    export VAULT_TOKEN
    vault kv get -mount=secret ft-transcendence/backend >/dev/null
    if vault kv get -field=MICROSOFT_CLIENT_SECRET -mount=secret ft-transcendence/backend >/dev/null 2>&1; then
      if [ "$1" = status ]; then echo configured; exit 0; fi
      if [ "${2:-0}" != 1 ]; then
        echo "Microsoft client secret already exists; refusing to overwrite it." >&2
        exit 1
      fi
    fi
    if [ "$1" = status ]; then echo missing; exit 0; fi
    vault kv patch -mount=secret ft-transcendence/backend MICROSOFT_CLIENT_SECRET=- >/dev/null
  '
  secret_state="$(compose run --rm -T --no-deps --entrypoint /bin/sh vault-init \
    -eu -c "${vault_command}" sh status)" ||
    fail "Could not check the Microsoft client secret in Vault."
  if [[ "${secret_state}" == "configured" && "${replace}" != "1" ]]; then
    printf 'Keeping the existing Microsoft client secret in Vault.\n'
    return
  fi
  [[ "${secret_state}" == "missing" || "${secret_state}" == "configured" ]] ||
    fail "Unexpected response while checking the Microsoft client secret in Vault."

  if [[ -n "${EVALUATOR_MICROSOFT_CLIENT_SECRET_FILE:-}" ]]; then
    [[ -f "${EVALUATOR_MICROSOFT_CLIENT_SECRET_FILE}" && -r "${EVALUATOR_MICROSOFT_CLIENT_SECRET_FILE}" ]] ||
      fail "The Microsoft client secret file is not a readable regular file."
    secret="$(cat -- "${EVALUATOR_MICROSOFT_CLIENT_SECRET_FILE}")" ||
      fail "Could not read the Microsoft client secret file."
    [[ -n "${secret}" ]] || fail "The Microsoft client secret file is empty."
  elif [[ -t 0 ]]; then
    printf 'Microsoft sign-in is optional. Enter the Entra client secret VALUE, or press Enter to skip.\n'
    read -r -s -p 'Microsoft client secret: ' secret
    printf '\n'
  fi
  [[ -n "${secret}" ]] || return 0
  if [[ "${secret}" =~ [[:space:]] ]]; then
    unset secret
    fail "The Microsoft client secret must not contain whitespace; provide the secret value, not an ID."
  fi
  if ! printf '%s' "${secret}" | compose run --rm -T --no-deps --entrypoint /bin/sh vault-init \
    -eu -c "${vault_command}" sh set "${replace}"; then
    unset secret
    fail "Could not save the Microsoft client secret in Vault."
  fi
  unset secret
  MICROSOFT_SECRET_ADDED=1
  printf 'Stored the Microsoft client secret in Vault.\n'
}

printf '==========================================\n'
printf '       PROJECT EVALUATOR SETUP\n'
printf '==========================================\n\n'

printf '[1/8] Checking system requirements...\n'
check_required_files
command -v docker >/dev/null 2>&1 || fail "Docker is required. Install Docker Engine or Docker Desktop."
command -v curl >/dev/null 2>&1 || fail "curl is required for application health checks."
command -v openssl >/dev/null 2>&1 || fail "OpenSSL is required for TLS certificate generation."
docker compose version >/dev/null 2>&1 || fail "Docker Compose is required. Install the Docker Compose plugin."
docker info >/dev/null 2>&1 || fail "The Docker daemon is not running or the current user cannot access it."

printf '\n[2/8] Preparing environment configuration...\n'
if [[ ! -e "${ENV_FILE}" && ! -L "${ENV_FILE}" ]]; then
  (umask 077 && cp "${PROJECT_ROOT}/.env.example" "${ENV_FILE}") ||
    fail "Could not create .env from .env.example."
  chmod 600 "${ENV_FILE}" ||
    fail "Could not restrict permissions on the newly created .env file."
  printf 'Created .env from .env.example; generated application secrets will remain in Vault.\n'
elif [[ ! -f "${ENV_FILE}" || ! -r "${ENV_FILE}" ]]; then
  fail ".env exists but is not a readable regular file; it was left unchanged."
else
  printf 'Keeping the existing .env unchanged.\n'
fi

[[ -n "${HOME:-}" && -d "${HOME}" ]] ||
  fail "HOME must point to an existing directory so Vault recovery material can be stored outside the repository."
RECOVERY_DIR="${EVALUATOR_VAULT_RECOVERY_DIR:-$(read_env_value EVALUATOR_VAULT_RECOVERY_DIR)}"
RECOVERY_DIR="${RECOVERY_DIR:-${HOME}/.local/share/ft_transcendence}"
if [[ -L "${RECOVERY_DIR}" || ( -e "${RECOVERY_DIR}" && ! -d "${RECOVERY_DIR}" ) ]]; then
  fail "Vault recovery directory is not a regular directory; it was left unchanged."
fi
mkdir -p "${RECOVERY_DIR}"
chmod 700 "${RECOVERY_DIR}" ||
  fail "Could not restrict permissions on the Vault recovery directory."
export EVALUATOR_VAULT_RECOVERY_DIR="${RECOVERY_DIR}"

WAF_HTTP_PORT="$(read_env_value WAF_HTTP_PORT)"
WAF_PORT="$(read_env_value WAF_HTTPS_PORT)"
WAF_ORIGIN="$(read_env_value WAF_PUBLIC_ORIGIN)"

WAF_HTTP_PORT="${WAF_HTTP_PORT:-8080}"
WAF_PORT="${WAF_PORT:-8443}"
WAF_ORIGIN="${WAF_ORIGIN:-https://localhost:${WAF_PORT}}"
WAF_ORIGIN="${WAF_ORIGIN%/}"

for port in "${WAF_HTTP_PORT}" "${WAF_PORT}"; do
  [[ "${port}" =~ ^[1-9][0-9]{0,4}$ ]] && (( port <= 65535 )) ||
    fail "WAF_HTTP_PORT and WAF_HTTPS_PORT must be valid TCP ports."
done
[[ "${WAF_HTTP_PORT}" != "${WAF_PORT}" ]] ||
  fail "HTTP and HTTPS ports must be different."

if [[ "${WAF_ORIGIN}" =~ ^https://(localhost|127\.0\.0\.1)(:([0-9]{1,5}))?$ ]]; then
  ORIGIN_PORT="${BASH_REMATCH[3]:-443}"
else
  fail "WAF_PUBLIC_ORIGIN must be an HTTPS origin for localhost or 127.0.0.1."
fi
[[ "${ORIGIN_PORT}" == "${WAF_PORT}" ]] ||
  fail "WAF_PUBLIC_ORIGIN's port must match WAF_HTTPS_PORT (${WAF_PORT})."

compose config --quiet || fail "Docker Compose configuration is invalid. Check .env and docker-compose.yml."
check_port_available "${WAF_PORT}"
check_port_available "${WAF_HTTP_PORT}"

bash "${SCRIPT_DIR}/generate-certs.sh" ||
  fail "TLS certificate generation failed."
printf '\n[3/8] Building Docker images...\n'
COMPOSE_LOGS_ENABLED=1
compose build backend frontend || fail "Building the backend or frontend image failed."

printf '\n[4/8] Starting infrastructure...\n'
compose up -d vault ||
  fail "Could not start Vault. Check Docker resources and the Vault logs."
compose up -d --force-recreate vault-init ||
  fail "Vault initialization or unsealing failed. Check the Vault logs."
compose up -d --wait --wait-timeout 180 postgres vault-agent ||
  fail "Infrastructure did not start healthy. Check Docker resources and the Vault/PostgreSQL logs."
configure_microsoft_secret

printf '\n[5/8] Waiting for PostgreSQL and verifying connectivity...\n'
database_ready="$(database_query 'SELECT 1;')" ||
  fail "PostgreSQL is not accepting queries."
[[ "${database_ready}" == "1" ]] ||
  fail "PostgreSQL returned an unexpected connectivity check result."

printf '\n[6/8] Applying and verifying database migrations...\n'
compose run --rm --no-deps backend python -m flask --app run db upgrade heads ||
  fail "Database migrations failed; existing database data was not reset."
expected_heads="$(
  compose run --rm --no-deps backend python -m flask --app run db heads |
    awk 'NF { print $1 }' |
    sort
)" || fail "Could not read the migration heads."
applied_heads="$(database_query 'SELECT version_num FROM alembic_version ORDER BY version_num;')" ||
  fail "Could not read the database migration state."
[[ -n "${expected_heads}" && "${expected_heads}" == "${applied_heads}" ]] ||
  fail "The database migration state does not match the repository migration heads."

printf '\n[7/8] Seeding demo data...\n'
compose run --rm --no-deps backend python -m flask --app run seed-demo ||
  fail "The existing demo seeder failed."
seed_check="$(
  database_query "
    SELECT
      (SELECT count(*) FROM users
        WHERE email ~ '^student([1-9]|[1-9][0-9]|100)@example[.]com$'
          AND role = 'student') = 100
      AND (SELECT count(*) FROM users
        WHERE email ~ '^instructor[1-5]@example[.]com$'
          AND role = 'instructor') = 5
      AND (SELECT count(*) FROM courses c
        JOIN users u ON u.id = c.instructor_id
        JOIN projects p ON p.course_id = c.id
        WHERE c.name LIKE 'Course %'
          AND c.academic_year = '2025/2026'
          AND u.email ~ '^instructor[1-5]@example[.]com$') >= 10;
  "
)" || fail "Could not verify the seeded demo records."
[[ "${seed_check}" == "t" ]] ||
  fail "The expected 100 students, 5 instructors, and 10 demo courses with projects are missing."

printf '\n[8/8] Starting and verifying the complete application...\n'
compose up -d --wait --wait-timeout 300 ||
  fail "One or more application services did not become healthy."
if [[ "${MICROSOFT_SECRET_ADDED}" == "1" ]]; then
  compose restart backend ||
    fail "Could not restart the backend after configuring Microsoft sign-in."
  compose up -d --wait --wait-timeout 180 backend ||
    fail "The backend did not become healthy after configuring Microsoft sign-in."
  compose exec -T waf nginx -s reload ||
    fail "Could not reload the gateway after restarting the backend."
fi
running_services="$(compose ps --status running --services)"
for service in postgres vault vault-agent backend frontend waf; do
  if ! grep -Fxq "${service}" <<<"${running_services}"; then
    fail "Required Docker Compose service '${service}' is not running."
  fi
done

schema_check="$(
  database_query "
    SELECT
      to_regclass('public.users') IS NOT NULL
      AND to_regclass('public.courses') IS NOT NULL
      AND to_regclass('public.projects') IS NOT NULL
      AND to_regclass('public.teams') IS NOT NULL
      AND to_regclass('public.tasks') IS NOT NULL
      AND EXISTS (SELECT 1 FROM alembic_version);
  "
)" || fail "Could not verify the migrated database schema."
[[ "${schema_check}" == "t" ]] ||
  fail "The database is missing one or more required application tables."

curl --noproxy '*' --fail --silent --show-error \
  --cacert "${PROJECT_ROOT}/waf/certs/localhost.pem" \
  --max-time 15 "${WAF_ORIGIN}/api/healthz" >/dev/null ||
  fail "The backend HTTPS health endpoint did not pass through the gateway."

curl --noproxy '*' --fail --silent --show-error \
  --cacert "${PROJECT_ROOT}/waf/certs/localhost.pem" \
  --max-time 15 "${WAF_ORIGIN}/" >/dev/null ||
  fail "The frontend did not respond through the HTTPS gateway."
if ! compose exec -T backend python - <<'PY'
import os
import hvac

client = hvac.Client(url=os.environ["VAULT_AGENT_ADDR"])
secret = client.secrets.kv.v2.read_secret_version(
    mount_point="secret", path="ft-transcendence/backend"
)["data"]["data"]
required = ("SECRET_KEY", "POSTGRES_DB", "POSTGRES_USER", "POSTGRES_PASSWORD")
if any(not secret.get(key) for key in required):
    raise SystemExit("Required backend secret is missing")
PY
then
  fail "Vault Agent authentication or backend secret access failed."
fi

printf '\n==========================================\n'
printf '       SETUP COMPLETED SUCCESSFULLY\n'
printf '==========================================\n\n'
printf 'Frontend:       %s/\n' "${WAF_ORIGIN}"
printf 'Backend health: %s/api/healthz\n' "${WAF_ORIGIN}"
printf 'Database:       PostgreSQL (private Compose network)\n\n'
printf 'Demo accounts (local evaluation only):\n'
printf '  Instructor:   instructor1@example.com\n'
printf '  Student:      student1@example.com\n'
printf '  Password:     Password123!\n'
printf '  Note:         The demo seeder does not create an admin account.\n\n'
printf 'To stop the application without removing data:\n'
printf '  docker compose down\n\n'
printf 'To view logs:\n'
printf '  docker compose logs -f\n\n'
printf '==========================================\n'