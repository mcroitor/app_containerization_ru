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

skip_runtime() {
    printf 'SKIP: runtime checks disabled\n'
}

finish_static() {
    printf 'OK: %s static checks passed\n' "$1"
}

finish_runtime() {
    if [ "${CHECK_RUNTIME:-1}" = "0" ]; then
        printf 'OK: %s static checks passed\n' "$1"
    else
        printf 'OK: %s runtime checks passed\n' "$1"
    fi
}

require_file() {
    [ -f "${PROJECT_DIR}/$1" ] || fail "missing file: $1"
}

require_nonempty() {
    [ -s "${PROJECT_DIR}/$1" ] || fail "file is empty or missing: $1"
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
    if ! tracked="$(git -C "${PROJECT_DIR}" ls-files 'secrets/*.txt' '.env' 2>&1)"; then
        fail "cannot check Git index: ${tracked}"
    fi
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
    local deadline=$((SECONDS + 30))
    while [ "${SECONDS}" -lt "${deadline}" ]; do
        if curl --connect-timeout 2 --max-time 5 -fsS -o /dev/null \
            "${BASE_URL}/index.php?page=home"; then
            return 0
        fi
        sleep 2
    done
    return 1
}

check_http_pages() {
    require_curl
    wait_for_http || fail "frontend is not available at ${BASE_URL}"

    check_page() {
        local page="$1"
        local marker="$2"
        local body
        body="$(curl --connect-timeout 2 --max-time 5 -fsS \
            "${BASE_URL}/index.php?page=${page}")" \
            || fail "page ${page} is not available"
        printf '%s' "${body}" | grep -qF -- "${marker}" \
            || fail "page ${page} does not contain expected marker"
    }

    check_page home "Добро пожаловать"
    check_page about "О курсе"
    check_page contacts "Контакты"

    local code
    code="$(curl --connect-timeout 2 --max-time 5 -sS -o /dev/null \
        -w '%{http_code}' "${BASE_URL}/index.php?page=missing-page")"
    [ "${code}" = "404" ] || fail "missing page returned HTTP ${code}, expected 404"

    pass "HTTP pages, distinct markers and 404 handling"
}

check_db_count() {
    require_docker

    local cid envs name user password password_file

    read_env() {
        printf '%s\n' "${envs}" | sed -n "s/^$1=//p" | head -n1
    }

    cid="$(compose ps -q database)" || fail "cannot find database container"
    [ -n "${cid}" ] || fail "database container is not running"

    envs="$(docker inspect --format '{{range .Config.Env}}{{println .}}{{end}}' "${cid}")" \
        || fail "cannot inspect database container"

    name="$(read_env MYSQL_DATABASE)"
    [ -n "${name}" ] || name="$(read_env MARIADB_DATABASE)"
    user="$(read_env MYSQL_USER)"
    [ -n "${user}" ] || user="$(read_env MARIADB_USER)"
    password="$(read_env MYSQL_PASSWORD)"
    [ -n "${password}" ] || password="$(read_env MARIADB_PASSWORD)"
    password_file="$(read_env MYSQL_PASSWORD_FILE)"
    [ -n "${password_file}" ] || password_file="$(read_env MARIADB_PASSWORD_FILE)"

    if [ -n "${password_file}" ]; then
        password="$(MSYS_NO_PATHCONV=1 docker exec "${cid}" cat "${password_file}" 2>/dev/null | tr -d '\r\n')" \
            || fail "cannot read database password file"
    fi

    [ -n "${name}" ] || fail "MYSQL_DATABASE/MARIADB_DATABASE is not configured"
    [ -n "${user}" ] || fail "MYSQL_USER/MARIADB_USER is not configured"
    [ -n "${password}" ] || fail "database password is not configured"

    local count
    count="$(MSYS_NO_PATHCONV=1 docker exec -e "MYSQL_PWD=${password}" "${cid}" mariadb \
        -u"${user}" -N -B "${name}" -e 'SELECT COUNT(*) FROM pages;' 2>/dev/null | tr -d '\r')" \
        || fail "cannot query MariaDB"

    [ "${count}" -ge 3 ] || fail "expected at least 3 pages, got ${count}"
    pass "MariaDB contains ${count} pages"
}

check_smoke_tests() {
    require_file tests/smoke.sh
    (cd "${PROJECT_DIR}" && BASE_URL="${BASE_URL}" bash tests/smoke.sh) \
        || fail "smoke tests failed"
    pass "smoke tests"
}

check_php_tests() {
    local required="${1:-0}"

    if [ ! -f "${PROJECT_DIR}/tests/tests.php" ]; then
        [ "${required}" = "0" ] || fail "missing file: tests/tests.php"
        return
    fi

    MSYS_NO_PATHCONV=1 compose exec -T backend php /var/www/tests/tests.php \
        || fail "PHP tests failed"
    pass "PHP tests"
}

require_image() {
    require_docker
    docker image inspect "$1" >/dev/null 2>&1 || fail "missing Docker image: $1"
}

check_image_http() {
    local image="$1"
    require_image "${image}"
    require_curl

    local cid port attempt
    cid="$(docker run -d --rm -P "${image}")" || fail "cannot start image: ${image}"

    for attempt in $(seq 1 15); do
        port="$(docker port "${cid}" 80/tcp 2>/dev/null | head -n1 | sed 's/.*://')"
        [ -n "${port}" ] && break
        sleep 1
    done

    if [ -z "${port}" ]; then
        docker rm -f "${cid}" >/dev/null 2>&1 || true
        fail "cannot determine published port for ${image}"
    fi

    local ok=0
    for attempt in $(seq 1 15); do
        if curl --connect-timeout 2 --max-time 5 -fsS \
            "http://localhost:${port}/" >/dev/null; then
            ok=1
            break
        fi
        sleep 1
    done

    if [ "${ok}" -ne 1 ]; then
        docker rm -f "${cid}" >/dev/null 2>&1 || true
        fail "image ${image} does not answer HTTP"
    fi

    docker rm -f "${cid}" >/dev/null 2>&1 || true
    pass "image ${image} answers HTTP"
}

check_php_extension() {
    local image="$1"
    local extension="$2"
    require_image "${image}"

    docker run --rm "${image}" php -r \
        "exit(extension_loaded('${extension}') ? 0 : 1);" \
        || fail "extension ${extension} is not loaded in ${image}"

    pass "extension ${extension} is loaded in ${image}"
}

check_named_container() {
    local name="$1"
    docker ps --filter "name=^${name}$" --format '{{.Names}}' | grep -q . \
        || fail "container is not running: ${name}"
    pass "container is running: ${name}"
}

check_container_port() {
    local name="$1"
    local port="$2"
    docker inspect "${name}" --format '{{json .NetworkSettings.Ports}}' \
        | grep -qF "${port}" \
        || fail "container ${name} does not publish ${port}"
    pass "container ${name} publishes ${port}"
}

check_container_mount() {
    local name="$1"
    local destination="$2"
    docker inspect "${name}" --format '{{json .Mounts}}' \
        | grep -qF "${destination}" \
        || fail "container ${name} has no mount to ${destination}"
    pass "container ${name} mounts ${destination}"
}

check_container_env_absent() {
    local name="$1"
    local variable="$2"
    if docker inspect "${name}" --format '{{range .Config.Env}}{{println .}}{{end}}' \
        | grep -q "^${variable}="; then
        fail "container ${name} exposes ${variable} in environment"
    fi
    pass "container ${name} does not expose ${variable}"
}

check_container_env_present() {
    local name="$1"
    local variable="$2"
    docker inspect "${name}" --format '{{range .Config.Env}}{{println .}}{{end}}' \
        | grep -q "^${variable}=" \
        || fail "container ${name} has no ${variable}"
    pass "container ${name} has ${variable}"
}
