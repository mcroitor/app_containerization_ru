#!/usr/bin/env bash
. "$(dirname "${BASH_SOURCE[0]}")/lib/common.sh"

require_file .env.example
require_file compose.yaml
require_contains compose.yaml "healthcheck"
require_contains compose.yaml "frontend"
require_contains compose.yaml "backend"
check_compose_config

if [ "${CHECK_RUNTIME:-1}" = "1" ]; then
    check_http_pages
    check_db_count
fi

pass "lab08 checks passed"
