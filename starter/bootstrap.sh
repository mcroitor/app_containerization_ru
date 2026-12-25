#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT_DIR="$(cd "${SCRIPT_DIR}/.." && pwd)"
LAB="${1:-}"
DEST="${2:-}"

if [ -z "${LAB}" ] || [ -z "${DEST}" ]; then
    printf 'usage: %s lab02..lab12 <destination>\n' "$0" >&2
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

mkdir -p "${DEST}"
git -C "${ROOT_DIR}/reference/mysite" archive "${TAG}" | tar -x -C "${DEST}"

printf 'Starter %s (%s) extracted to %s\n' "${LAB}" "${TAG}" "${DEST}"
