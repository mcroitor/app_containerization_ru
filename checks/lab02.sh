#!/usr/bin/env bash
. "$(dirname "${BASH_SOURCE[0]}")/lib/common.sh"

require_git_repo
require_file site/static/index.html
require_file site/static/styles.css
require_file vm/README.md

pass "lab02 checks passed"
