#!/usr/bin/env bash
. "$(dirname "${BASH_SOURCE[0]}")/lib/common.sh"

require_file scripts/run-nginx.sh
require_executable scripts/run-nginx.sh
require_image mysite-nginx:dev

pass "lab04 checks passed"
