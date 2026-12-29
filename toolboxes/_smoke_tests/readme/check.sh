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

ref=.toolboxes/readme_toolbox/practices/skills/readme-authoring/references/GLOSSARY.md
[ -f "$ref" ] || fail "readme-authoring references/GLOSSARY.md not installed"
cmp -s "$ref" ../../readme/GLOSSARY.md || fail "installed references/GLOSSARY.md differs from toolboxes/readme/GLOSSARY.md"
[ ! -e .toolboxes/readme_toolbox/practices/skills/readme-authoring/references/sections.md ] \
  || fail "stale sections.md still present"
[ ! -e practices ] || fail "consumer project unexpectedly got a top-level practices/ directory"

echo "* my section" >> "$f"
devenv shell -- true >/dev/null 2>&1
grep -qx '\* my section' "$f" || fail "re-entry overwrote readme.org"

assert_no_eca

echo "PASS: readme toolbox"
