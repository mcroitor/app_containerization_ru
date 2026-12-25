#!/usr/bin/env bash
. "$(dirname "${BASH_SOURCE[0]}")/lib/common.sh"

require_file site/static/index.html
require_file versions.env
require_file docker/nginx/Dockerfile
require_contains docker/nginx/Dockerfile "FROM"
require_contains docker/nginx/Dockerfile "COPY"

if [ "${CHECK_RUNTIME:-1}" = "1" ]; then
    check_image_http mysite-nginx:dev
else
    skip_runtime
fi

finish_static "lab03"
