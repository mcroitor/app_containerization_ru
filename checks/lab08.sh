#!/usr/bin/env bash
. "$(dirname "${BASH_SOURCE[0]}")/lib/common.sh"

require_file .env.example
require_file compose.yaml

compose_config="$(compose config)"
printf '%s' "${compose_config}" | grep -qF "healthcheck:" \
    || fail "compose configuration has no healthcheck"
printf '%s' "${compose_config}" | grep -qF "frontend:" \
    || fail "compose configuration has no frontend network"
printf '%s' "${compose_config}" | grep -qF "backend:" \
    || fail "compose configuration has no backend network"

check_compose_config

if [ "${CHECK_RUNTIME:-1}" = "1" ]; then
    check_http_pages
    check_db_count
else
    skip_runtime
fi

finish_runtime "lab08"
