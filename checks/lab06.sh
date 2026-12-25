#!/usr/bin/env bash
. "$(dirname "${BASH_SOURCE[0]}")/lib/common.sh"

require_file site/app/index.php
require_file site/app/pages.php
require_file docker/nginx/default.conf
require_contains docker/nginx/default.conf "fastcgi_pass backend:9000"
require_not_exists site/static/index.html

if [ "${CHECK_RUNTIME:-1}" = "1" ]; then
    check_http_pages
else
    skip_runtime
fi

finish_static "lab06"
