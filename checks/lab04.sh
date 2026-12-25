#!/usr/bin/env bash
. "$(dirname "${BASH_SOURCE[0]}")/lib/common.sh"

require_file scripts/run-nginx.sh
require_executable scripts/run-nginx.sh

if [ "${CHECK_RUNTIME:-1}" = "1" ]; then
    check_named_container mysite-nginx
    check_container_port mysite-nginx "80/tcp"
    check_container_mount mysite-nginx "/usr/share/nginx/html"
else
    skip_runtime
fi

finish_static "lab04"
