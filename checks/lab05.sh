#!/usr/bin/env bash
. "$(dirname "${BASH_SOURCE[0]}")/lib/common.sh"

require_file docker/backend/Dockerfile
require_file docker/backend/Dockerfile.raw
require_file docker/backend/php.ini
require_file site/app/index.php

if [ "${CHECK_RUNTIME:-1}" = "1" ]; then
    check_php_extension mysite-backend:dev pdo_mysql
else
    skip_runtime
fi

finish_static "lab05"
