#!/usr/bin/env bash
# Smoke test for the readme toolbox.
set -euo pipefail
# shellcheck source=../lib.sh
source "$(dirname "$0")/../lib.sh"

smoke_setup

smoke_enter_tty

f=.toolboxes/readme_toolbox/readme.org

[ -f "$f" ] || fail "readme.org not seeded"
cmp -s "$f" ../../readme/templates/readme.org || fail "readme.org differs from template"
grep -qx '#+EXPORT_FILE_NAME: ../../README.md' "$f" || fail "export target is not README.md in the project root"
[ -e .toolboxes/readme_toolbox/glossary.org ] && fail "readme toolbox still seeds glossary.org"
grep -q '✔ readme toolbox available' "$log" || fail "announce line not printed under a tty"

echo "* my section" >> "$f"
devenv shell -- true >/dev/null 2>&1
grep -qx '\* my section' "$f" || fail "re-entry overwrote readme.org"

assert_no_eca

echo "PASS: readme toolbox"
