#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
LAB="${1:-}"
DEST="${2:-}"

if [ -z "${LAB}" ] || [ -z "${DEST}" ]; then
    printf 'usage: %s labNN <existing-project-dir>\n' "$0" >&2
    exit 2
fi

OVERLAY_DIR="${SCRIPT_DIR}/${LAB}/files"

if [ ! -d "${OVERLAY_DIR}" ]; then
    printf 'No additional starter files for %s\n' "${LAB}"
    exit 0
fi

mkdir -p "${DEST}"

copied=0
skipped=0

while IFS= read -r -d '' source; do
    relative="${source#${OVERLAY_DIR}/}"
    target="${DEST}/${relative}"

    if [ -e "${target}" ]; then
        printf 'skip existing: %s\n' "${relative}"
        skipped=$((skipped + 1))
        continue
    fi

    mkdir -p "$(dirname "${target}")"
    cp "${source}" "${target}"
    printf 'added: %s\n' "${relative}"
    copied=$((copied + 1))
done < <(find "${OVERLAY_DIR}" -type f -print0)

printf 'Starter %s: added %d file(s), skipped %d existing file(s)\n' \
    "${LAB}" "${copied}" "${skipped}"
