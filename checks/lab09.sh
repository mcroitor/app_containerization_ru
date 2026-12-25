#!/usr/bin/env bash
. "$(dirname "${BASH_SOURCE[0]}")/lib/common.sh"

require_file .github/workflows/ci.yml
require_file tests/smoke.sh
require_file tests/tests.php
require_file compose.yaml
require_contains .github/workflows/ci.yml "mysite-nginx"
require_contains .github/workflows/ci.yml "mysite-backend"
check_compose_config

if [ "${CHECK_RUNTIME:-1}" = "1" ]; then
    check_http_pages
    check_smoke_tests
    check_php_tests 1
else
    skip_runtime
fi

finish_runtime "lab09"
