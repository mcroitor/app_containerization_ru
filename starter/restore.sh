#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT_DIR="$(cd "${SCRIPT_DIR}/.." && pwd)"
REFERENCE_DIR="${ROOT_DIR}/reference/mysite"
LAB="${1:-}"
DEST="${2:-}"

if [ -z "${LAB}" ] || [ -z "${DEST}" ]; then
    printf 'usage: %s lab02..lab12 <empty-destination>\n' "$0" >&2
    exit 2
fi

case "${LAB}" in
    lab02) TAG="checkpoint-lab01" ;;
    lab03) TAG="checkpoint-lab02" ;;
    lab04) TAG="checkpoint-lab03" ;;
    lab05) TAG="checkpoint-lab04" ;;
    lab06) TAG="checkpoint-lab05" ;;
    lab07) TAG="checkpoint-lab06" ;;
    lab08) TAG="checkpoint-lab07" ;;
    lab09) TAG="checkpoint-lab08" ;;
    lab10) TAG="checkpoint-lab09" ;;
    lab11) TAG="checkpoint-lab10" ;;
    lab12) TAG="checkpoint-lab11" ;;
    *)
        printf 'unsupported lab: %s\n' "${LAB}" >&2
        exit 2
        ;;
esac

if ! reference_top="$(git -C "${REFERENCE_DIR}" rev-parse --show-toplevel 2>/dev/null)"; then
    printf 'Error: reference/mysite is not a Git repository\n' >&2
    exit 1
fi

if [ "$(cd "${reference_top}" && pwd -P)" != "$(cd "${REFERENCE_DIR}" && pwd -P)" ]; then
    printf 'Error: reference/mysite is not a separate Git repository\n' >&2
    exit 1
fi

if ! git -C "${REFERENCE_DIR}" rev-parse --verify "refs/tags/${TAG}^{commit}" >/dev/null 2>&1; then
    printf 'Error: tag %s does not exist in reference/mysite\n' "${TAG}" >&2
    exit 1
fi

if [ -d "${DEST}" ] && [ -n "$(ls -A -- "${DEST}")" ]; then
    printf 'Error: destination is not empty: %s\n' "${DEST}" >&2
    printf 'Use an empty recovery directory, then transfer files manually.\n' >&2
    exit 1
fi

mkdir -p "${DEST}"
dest_unix="$(cygpath -u "${DEST}" 2>/dev/null || printf '%s' "${DEST}")"
git -C "${REFERENCE_DIR}" archive "${TAG}" | tar -x -C "${dest_unix}"

printf 'Restored %s from %s to %s\n' "${LAB}" "${TAG}" "${DEST}"
