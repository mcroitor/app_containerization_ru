#!/usr/bin/env bash
. "$(dirname "${BASH_SOURCE[0]}")/lib/common.sh"

require_file docker/backend/Dockerfile
require_file docker/backend/Dockerfile.raw
require_contains docker/backend/Dockerfile "alpine"
require_contains docker/backend/Dockerfile.raw "bookworm"
require_image mysite-backend:dev

pass "lab10 checks passed"
