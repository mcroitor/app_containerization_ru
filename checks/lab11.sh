#!/usr/bin/env bash
. "$(dirname "${BASH_SOURCE[0]}")/lib/common.sh"

require_file secrets/README.md
require_file scripts/init-secrets.sh
require_executable scripts/init-secrets.sh
require_file secrets/db_password.txt
require_file compose.yaml
require_contains compose.yaml "secrets:"
require_contains compose.yaml "db_password"
require_no_tracked_secrets
check_compose_config

if [ "${CHECK_RUNTIME:-1}" = "1" ]; then
    check_http_pages
    check_db_count

    backend_id="$(compose ps -q backend)"
    database_id="$(compose ps -q database)"
    [ -n "${backend_id}" ] || fail "backend container is not running"
    [ -n "${database_id}" ] || fail "database container is not running"

    check_container_env_present "${backend_id}" DB_PASSWORD_FILE
    check_container_env_absent "${backend_id}" DB_PASSWORD
    check_container_env_present "${database_id}" MYSQL_PASSWORD_FILE
    check_container_env_absent "${database_id}" MYSQL_PASSWORD
else
    skip_runtime
fi

finish_runtime "lab11"
