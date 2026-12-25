#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_DIR="$(cd "${SCRIPT_DIR}/.." && pwd)"
cd "${PROJECT_DIR}"

BASE_URL="${BASE_URL:-http://localhost:8080}"

if [ -f .env ]; then
    set -a
    # shellcheck disable=SC1091
    . ./.env
    set +a
fi

DB_NAME="${DB_NAME:-mysite}"
DB_USER="${DB_USER:-app}"
DB_PASSWORD="${DB_PASSWORD:-app_password}"

if [ -f secrets/db_password.txt ]; then
    DB_PASSWORD="$(tr -d '\r\n' < secrets/db_password.txt)"
fi

fail() {
    printf 'FAIL: %s\n' "$1" >&2
    exit 1
}

wait_for_http() {
    local url="$1"
    local attempt

    for attempt in $(seq 1 30); do
        if curl -fsS -o /dev/null "${url}"; then
            return 0
        fi
        sleep 2
    done

    return 1
}

wait_for_http "${BASE_URL}/index.php?page=home" || fail "frontend is not available at ${BASE_URL}"

home="$(curl -fsSL "${BASE_URL}/")"
printf '%s' "${home}" | grep -q "Главная" || fail "home page does not contain the expected title"

for page in home about contacts; do
    body="$(curl -fsS "${BASE_URL}/index.php?page=${page}")"
    printf '%s' "${body}" | grep -q "class=\"container\"" || fail "page ${page} is not rendered"
done

missing_code="$(curl -sS -o /dev/null -w '%{http_code}' "${BASE_URL}/index.php?page=missing-page")"
[ "${missing_code}" = "404" ] || fail "missing page returned HTTP ${missing_code}, expected 404"

curl -fsS "${BASE_URL}/styles.css" | grep -q "container" || fail "styles.css is not served"

page_count="$(
    docker compose exec -T \
        -e "MYSQL_PWD=${DB_PASSWORD}" \
        database mariadb \
        -u"${DB_USER}" \
        -N -B \
        "${DB_NAME}" \
        -e "SELECT COUNT(*) FROM pages;"
)"

[ "${page_count}" -ge 3 ] || fail "expected at least 3 pages, got ${page_count}"

printf 'OK: HTTP, 404 handling, static assets and MariaDB checks passed.\n'
