#!/usr/bin/env bash
set -uo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT_DIR="$(cd "${SCRIPT_DIR}/.." && pwd)"
CHECK="${ROOT_DIR}/checks/check.sh"

tmp_dir="$(mktemp -d)"
trap 'rm -rf "${tmp_dir}"' EXIT

fail() {
    printf 'FAIL: %s\n' "$*" >&2
    exit 1
}

run_expect() {
    local expected="$1"
    shift

    local output code
    output="$("$@" 2>&1)"
    code=$?

    if [ "${code}" -ne "${expected}" ]; then
        printf '%s\n' "${output}" >&2
        fail "expected exit code ${expected}, got ${code}: $*"
    fi

    printf '%s\n' "${output}"
}

printf '1. unknown lab\n'
run_expect 2 "${CHECK}" lab99 >/dev/null

printf '2. missing project directory\n'
run_expect 1 env PROJECT_DIR="${tmp_dir}/missing" "${CHECK}" lab01 >/dev/null

printf '3. empty project\n'
mkdir -p "${tmp_dir}/empty"
run_expect 1 env PROJECT_DIR="${tmp_dir}/empty" "${CHECK}" lab01 >/dev/null

printf '4. positive Lab01 fixture\n'
good="${tmp_dir}/good"
mkdir -p "${good}/site/static"
git -C "${good}" init -q
touch "${good}/README.md" "${good}/.gitignore"
touch "${good}/site/static/index.html" "${good}/site/static/styles.css"
touch "${good}/site/static/about.html" "${good}/site/static/contacts.html"

output="$(run_expect 0 env PROJECT_DIR="${good}" CHECK_RUNTIME=0 "${CHECK}" lab01)"
printf '%s' "${output}" | grep -q 'static checks passed' \
    || fail "static result is not marked as static"

printf '%s\n' "OK: positive Lab01 fixture"

printf '5. negative Lab01 fixture\n'
rm "${good}/site/static/index.html"
run_expect 1 env PROJECT_DIR="${good}" CHECK_RUNTIME=0 "${CHECK}" lab01 >/dev/null

printf '6. default project is current directory\n'
output="$(cd "${good}" && git checkout -- site/static/index.html 2>/dev/null || touch site/static/index.html; CHECK_RUNTIME=0 "${CHECK}" lab01)"
printf '%s' "${output}" | grep -q "Project: ${good}" \
    || fail "check did not use the current directory by default"

printf '7. invalid CHECK_RUNTIME\n'
run_expect 2 env PROJECT_DIR="${good}" CHECK_RUNTIME=2 "${CHECK}" lab01 >/dev/null

printf '8. negative Lab12 fixture\n'
mkdir -p "${tmp_dir}/empty12"
run_expect 1 env PROJECT_DIR="${tmp_dir}/empty12" CHECK_RUNTIME=0 "${CHECK}" lab12 >/dev/null

printf 'OK: all self-tests passed\n'
