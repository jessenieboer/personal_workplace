#!/usr/bin/env bash
# Smoke test for the standard_project toolbox: it enters, ignores itself,
# and no longer contributes a dir-locals fragment (emacs owns journal capture).
set -euo pipefail
# shellcheck source=../lib.sh
source "$(dirname "$0")/../lib.sh"

smoke_setup

smoke_enter_tty

[ -e .toolboxes/standard_project_toolbox/standard_project_toolbox_dir_locals ] && fail "standard_project still generates a dir-locals fragment"
grep -qx '.toolboxes/standard_project_toolbox/' .toolboxes/standard_project_toolbox/settings/.gitignore || fail "settings/.gitignore lacks the folder line"
[ ! -e .toolboxes/standard_project_toolbox/.gitignore ] || fail "standard_project_toolbox wrote a folder .gitignore"
grep -q '"Journal entry"' .dir-locals.el || fail "journal capture (from the emacs toolbox) missing from .dir-locals.el"
[ "$(grep -c '"Journal entry"' .dir-locals.el)" = 1 ] || fail "journal template is not in .dir-locals.el exactly once"
grep -q '✔ standard project toolbox available' "$log" || fail "announce line not printed under a tty"

assert_no_eca

echo "PASS: standard_project toolbox"
