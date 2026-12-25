#!/usr/bin/env bash
. "$(dirname "${BASH_SOURCE[0]}")/lib/common.sh"

require_file docker/backend/Dockerfile
require_file docker/backend/Dockerfile.raw
require_file docker/backend/php.ini
require_file site/app/index.php
require_contains docker/backend/Dockerfile "pdo_mysql"
require_image mysite-backend:dev

pass "lab05 checks passed"
