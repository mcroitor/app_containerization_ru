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
fi

pass "lab11 checks passed"
