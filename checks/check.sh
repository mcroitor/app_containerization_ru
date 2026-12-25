#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT_DIR="$(cd "${SCRIPT_DIR}/.." && pwd)"

PROJECT_DIR="${PROJECT_DIR:-$(pwd)}"
if [ ! -d "${PROJECT_DIR}" ]; then
    printf 'FAIL: project directory does not exist: %s\n' "${PROJECT_DIR}" >&2
    exit 1
fi
PROJECT_DIR="$(cd "${PROJECT_DIR}" && pwd)"
export PROJECT_DIR

case "${CHECK_RUNTIME:-1}" in
    0|1) ;;
    *)
        printf 'FAIL: CHECK_RUNTIME must be 0 or 1, got: %s\n' "${CHECK_RUNTIME}" >&2
        exit 2
        ;;
esac

printf 'Project: %s\n' "${PROJECT_DIR}"
if [ "${CHECK_RUNTIME:-1}" = "0" ]; then
    printf 'Runtime checks: disabled\n'
else
    printf 'Runtime checks: enabled\n'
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
