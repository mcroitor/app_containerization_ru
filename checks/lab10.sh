#!/usr/bin/env bash
. "$(dirname "${BASH_SOURCE[0]}")/lib/common.sh"

require_file docker/backend/Dockerfile
require_file docker/backend/Dockerfile.raw
require_contains docker/backend/Dockerfile "alpine"
require_contains docker/backend/Dockerfile.raw "bookworm"
require_image mysite-backend:raw
require_image mysite-backend:dev

if [ "${CHECK_RUNTIME:-1}" = "1" ]; then
    raw_size="$(docker image inspect --format '{{.Size}}' mysite-backend:raw)"
    slim_size="$(docker image inspect --format '{{.Size}}' mysite-backend:dev)"

    [ "${slim_size}" -lt "${raw_size}" ] \
        || fail "optimized image is not smaller: raw=${raw_size}, optimized=${slim_size}"

    check_php_extension mysite-backend:dev pdo_mysql
    pass "optimized image is smaller: raw=${raw_size}, optimized=${slim_size}"
else
    skip_runtime
fi

finish_static "lab10"
