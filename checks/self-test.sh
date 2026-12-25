#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT_DIR="$(cd "${SCRIPT_DIR}/.." && pwd)"

tmp_dir="$(mktemp -d)"
trap 'rm -rf "${tmp_dir}"' EXIT

if PROJECT_DIR="${tmp_dir}" CHECK_RUNTIME=0 "${ROOT_DIR}/checks/check.sh" lab01 >/dev/null 2>&1; then
    printf 'FAIL: lab01 check passed on an empty directory\n' >&2
    exit 1
fi

printf 'OK: negative lab01 check\n'

if PROJECT_DIR="${tmp_dir}" CHECK_RUNTIME=0 "${ROOT_DIR}/checks/check.sh" lab12 >/dev/null 2>&1; then
    printf 'FAIL: lab12 check passed on an empty directory\n' >&2
    exit 1
fi

printf 'OK: negative lab12 check\n'
