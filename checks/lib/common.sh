#!/usr/bin/env bash
set -u

PROJECT_DIR="${PROJECT_DIR:-$(pwd)}"
BASE_URL="${BASE_URL:-http://localhost:8080}"
COMPOSE_FILE="${COMPOSE_FILE:-compose.yaml}"

fail() {
    printf 'FAIL: %s\n' "$*" >&2
    exit 1
}

pass() {
    printf 'OK: %s\n' "$*"
}

require_file() {
    [ -f "${PROJECT_DIR}/$1" ] || fail "missing file: $1"
}

require_dir() {
    [ -d "${PROJECT_DIR}/$1" ] || fail "missing directory: $1"
}

require_executable() {
    [ -x "${PROJECT_DIR}/$1" ] || fail "file is not executable: $1"
}

require_contains() {
    grep -qF -- "$2" "${PROJECT_DIR}/$1" || fail "$1 does not contain: $2"
}

require_not_exists() {
    [ ! -e "${PROJECT_DIR}/$1" ] || fail "unexpected path exists: $1"
}

require_git_repo() {
    git -C "${PROJECT_DIR}" rev-parse --is-inside-work-tree >/dev/null 2>&1 \
        || fail "project is not a Git repository"
}

require_git_tag() {
    git -C "${PROJECT_DIR}" tag --list "$1" | grep -q . || fail "missing Git tag: $1"
}

require_no_tracked_secrets() {
    local tracked
    tracked="$(git -C "${PROJECT_DIR}" ls-files 'secrets/*.txt' 2>/dev/null || true)"
    [ -z "${tracked}" ] || fail "secret files are tracked by Git: ${tracked}"
}

require_docker() {
    command -v docker >/dev/null 2>&1 || fail "docker is not available"
}

require_curl() {
    command -v curl >/dev/null 2>&1 || fail "curl is not available"
}

compose() {
    (cd "${PROJECT_DIR}" && docker compose -f "${COMPOSE_FILE}" "$@")
}

compose_prod() {
    (cd "${PROJECT_DIR}" && docker compose -f compose.prod.yaml "$@")
}

check_compose_config() {
    require_docker
    if [ ! -f "${PROJECT_DIR}/.env" ] && [ -f "${PROJECT_DIR}/.env.example" ]; then
        fail ".env is missing; run: cp .env.example .env"
    fi
    compose config >/dev/null || fail "compose configuration is invalid"
}

check_compose_prod_config() {
    require_docker
    require_file compose.prod.yaml
    compose_prod config >/dev/null || fail "compose.prod.yaml is invalid"
}

wait_for_http() {
    local attempt
    for attempt in $(seq 1 30); do
        if curl -fsS -o /dev/null "${BASE_URL}/index.php?page=home"; then
            return 0
        fi
        sleep 2
    done
    return 1
}

check_http_pages() {
    require_curl
    wait_for_http || fail "frontend is not available at ${BASE_URL}"

    local page body
    for page in home about contacts; do
        body="$(curl -fsS "${BASE_URL}/index.php?page=${page}")" \
            || fail "page ${page} is not available"
        printf '%s' "${body}" | grep -q 'class="container"' \
            || fail "page ${page} is not rendered"
    done

    local code
    code="$(curl -sS -o /dev/null -w '%{http_code}' "${BASE_URL}/index.php?page=missing-page")"
    [ "${code}" = "404" ] || fail "missing page returned HTTP ${code}, expected 404"

    pass "HTTP pages and 404 handling"
}

check_db_count() {
    require_docker

    local password="${DB_PASSWORD:-app_password}"
    local user="${DB_USER:-app}"
    local name="${DB_NAME:-mysite}"

    if [ -f "${PROJECT_DIR}/secrets/db_password.txt" ]; then
        password="$(tr -d '\r\n' < "${PROJECT_DIR}/secrets/db_password.txt")"
    fi

    local count
    count="$(compose exec -T -e "MYSQL_PWD=${password}" database mariadb \
        -u"${user}" -N -B "${name}" -e 'SELECT COUNT(*) FROM pages;' 2>/dev/null | tr -d '\r')" \
        || fail "cannot query MariaDB"

    [ "${count}" -ge 3 ] || fail "expected at least 3 pages, got ${count}"
    pass "MariaDB contains ${count} pages"
}

check_php_tests() {
    if [ -f "${PROJECT_DIR}/tests/tests.php" ]; then
        MSYS_NO_PATHCONV=1 compose exec -T backend php /var/www/tests/tests.php \
            || fail "PHP tests failed"
        pass "PHP tests"
    fi
}

require_image() {
    require_docker
    docker image inspect "$1" >/dev/null 2>&1 || fail "missing Docker image: $1"
}
