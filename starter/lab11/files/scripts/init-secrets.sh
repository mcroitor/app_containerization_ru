#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_DIR="$(cd "${SCRIPT_DIR}/.." && pwd)"
SECRETS_DIR="${PROJECT_DIR}/secrets"

mkdir -p "${SECRETS_DIR}"

create_secret() {
    local name="$1"
    local value="$2"

    if [ -f "${SECRETS_DIR}/${name}" ]; then
        printf 'exists: secrets/%s\n' "${name}"
        return
    fi

    printf '%s\n' "${value}" > "${SECRETS_DIR}/${name}"
    chmod 600 "${SECRETS_DIR}/${name}"
    printf 'created: secrets/%s\n' "${name}"
}

create_secret "db_password.txt" "app_password"
create_secret "db_root_password.txt" "root_password"

printf 'Training secrets are ready in secrets/. They are not for real use.\n'
