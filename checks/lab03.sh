#!/usr/bin/env bash
. "$(dirname "${BASH_SOURCE[0]}")/lib/common.sh"

require_file site/static/index.html
require_file versions.env
require_file docker/nginx/Dockerfile
require_contains docker/nginx/Dockerfile "FROM"
require_contains docker/nginx/Dockerfile "COPY"
require_image mysite-nginx:dev

pass "lab03 checks passed"
