#!/usr/bin/env bash
. "$(dirname "${BASH_SOURCE[0]}")/lib/common.sh"

require_file compose.yaml
require_file sql/schema.sql
require_file sql/seed.sql
require_file site/app/index.php
require_contains compose.yaml "mariadb"
require_contains compose.yaml "db_data"
check_compose_config

if [ "${CHECK_RUNTIME:-1}" = "1" ]; then
    check_http_pages
    check_db_count
else
    skip_runtime
fi

finish_runtime "lab07"
