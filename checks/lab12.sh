#!/usr/bin/env bash
. "$(dirname "${BASH_SOURCE[0]}")/lib/common.sh"

require_file compose.prod.yaml
require_file docs/architecture.md
require_file docs/runbook.md
require_file check.sh
require_git_tag v1.0.0
require_no_tracked_secrets
check_compose_prod_config

pass "lab12 checks passed"
