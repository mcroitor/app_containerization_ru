#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT_DIR="$(cd "${SCRIPT_DIR}/.." && pwd)"

if [ -z "${PROJECT_DIR:-}" ]; then
    if [ -d "${ROOT_DIR}/reference/mysite" ]; then
        PROJECT_DIR="${ROOT_DIR}/reference/mysite"
    else
        PROJECT_DIR="$(pwd)"
    fi
fi

case "${1:-}" in
    lab01|lab02|lab03|lab04|lab05|lab06|lab07|lab08|lab09|lab10|lab11|lab12)
        # shellcheck disable=SC1091
        . "${SCRIPT_DIR}/${1}.sh"
        ;;
    *)
        printf 'usage: %s lab01..lab12\n' "$0" >&2
        exit 2
        ;;
esac
