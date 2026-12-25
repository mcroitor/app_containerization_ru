#!/usr/bin/env bash
. "$(dirname "${BASH_SOURCE[0]}")/lib/common.sh"

require_file compose.prod.yaml
require_file docs/architecture.md
require_file docs/runbook.md
require_file check.sh
require_git_tag v1.0.0
require_no_tracked_secrets
check_compose_prod_config

prod_config="$(compose_prod config)"

printf '%s' "${prod_config}" | grep -qE 'mysite-nginx:[^ ]+' \
    || fail "compose.prod.yaml does not reference mysite-nginx"
printf '%s' "${prod_config}" | grep -qE 'mysite-backend:[^ ]+' \
    || fail "compose.prod.yaml does not reference mysite-backend"
if printf '%s' "${prod_config}" | grep -q 'build:'; then
    fail "compose.prod.yaml must not build images"
fi

if printf '%s' "${prod_config}" | grep -qE 'source: .*[/\\]site[/\\](app|static|templates)([/\\]|$)'; then
    fail "compose.prod.yaml mounts application source code"
fi

printf '%s' "${prod_config}" | grep -q 'docker-entrypoint-initdb.d' \
    || fail "compose.prod.yaml does not initialize MariaDB from sql/"

nginx_tag="$(printf '%s\n' "${prod_config}" | sed -n 's/.*mysite-nginx:\([^ ]*\).*/\1/p' | head -n1)"
backend_tag="$(printf '%s\n' "${prod_config}" | sed -n 's/.*mysite-backend:\([^ ]*\).*/\1/p' | head -n1)"
[ -n "${nginx_tag}" ] && [ "${nginx_tag}" = "${backend_tag}" ] \
    || fail "nginx and backend image tags differ: ${nginx_tag} / ${backend_tag}"

if [ "${CHECK_RUNTIME:-1}" = "1" ]; then
    check_http_pages

    COMPOSE_FILE="compose.prod.yaml"
    export COMPOSE_FILE
    check_db_count

    backend_id="$(compose_prod ps -q backend)"
    [ -n "${backend_id}" ] || fail "production backend container is not running"
    uid="$(docker exec "${backend_id}" id -u)"
    [ "${uid}" != "0" ] || fail "production backend runs as root"

    for service in frontend backend; do
        cid="$(compose_prod ps -q "${service}")"
        [ -n "${cid}" ] || fail "production ${service} container is not running"
        if docker inspect "${cid}" --format '{{json .Mounts}}' | grep -q '/var/www/html'; then
            fail "production ${service} mounts source code into /var/www/html"
        fi
    done
else
    skip_runtime
fi

finish_runtime "lab12"
