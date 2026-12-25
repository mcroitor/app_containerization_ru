#!/usr/bin/env bash
. "$(dirname "${BASH_SOURCE[0]}")/lib/common.sh"

require_git_repo
require_file README.md
require_file .gitignore
require_file site/static/index.html
require_file site/static/styles.css
require_file site/static/about.html
require_file site/static/contacts.html

pass "lab01 checks passed"
