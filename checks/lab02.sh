#!/usr/bin/env bash
. "$(dirname "${BASH_SOURCE[0]}")/lib/common.sh"

require_git_repo
require_file site/static/index.html
require_file site/static/styles.css
require_file vm/README.md

if [ "${CHECK_RUNTIME:-1}" = "1" ]; then
    if [ -n "${VM_URL:-}" ]; then
        require_curl
        curl --connect-timeout 2 --max-time 5 -fsS "${VM_URL}" >/dev/null \
            || fail "VM site is not available at ${VM_URL}"
        pass "VM site is available"
    else
        printf 'SKIP: VM_URL is not set; VM runtime check skipped\n'
    fi
fi

finish_static "lab02"
