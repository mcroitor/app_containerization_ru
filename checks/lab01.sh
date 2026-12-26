#!/usr/bin/env bash
. "$(dirname "${BASH_SOURCE[0]}")/lib/common.sh"

require_git_repo
require_file README.md
require_file .gitignore
require_file site/static/index.html
require_file site/static/styles.css
require_file site/static/about.html
require_file site/static/contacts.html

for file in README.md .gitignore site/static/index.html site/static/styles.css site/static/about.html site/static/contacts.html; do
    require_nonempty "${file}"
done

require_contains README.md "mysite"
require_contains README.md "site/static"
require_contains .gitignore ".env"
require_contains site/static/styles.css "body"
require_contains site/static/styles.css ".container"

require_link() {
    local file="$1"
    local pattern="$2"
    local label="$3"

    grep -qE "${pattern}" "${PROJECT_DIR}/site/static/${file}" \
        || fail "site/static/${file} does not link to ${label}"
}

check_page() {
    local file="$1"

    require_contains "site/static/${file}" "<h1"
    require_contains "site/static/${file}" "<nav"
    require_contains "site/static/${file}" "<main"

    require_link "${file}" 'href="(/|(\./)?index\.html)"' "index.html"
    require_link "${file}" 'href="(/|\./)?about\.html"' "about.html"
    require_link "${file}" 'href="(/|\./)?contacts\.html"' "contacts.html"
    require_link "${file}" 'href="(/|\./)?styles\.css"' "styles.css"
}

check_page index.html
check_page about.html
check_page contacts.html

if grep -RqiE 'lorem ipsum|TODO' "${PROJECT_DIR}/site/static"; then
    fail "placeholder text found in site/static"
fi

finish_static "lab01"
