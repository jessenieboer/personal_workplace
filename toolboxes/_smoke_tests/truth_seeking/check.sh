#!/usr/bin/env bash
# Smoke test for the truth_seeking toolbox.
set -euo pipefail
# shellcheck source=../lib.sh
source "$(dirname "$0")/../lib.sh"

smoke_setup

smoke_enter_tty

grep -q '✔ truth_seeking toolbox available' "$log" || fail "announce line not printed under a tty"

# Practices are mirrored under the toolbox folder and match the source.
for file in LIBRARIAN.md skills/truth-seeking/SKILL.md; do
  [ -f ".toolboxes/truth_seeking_toolbox/practices/$file" ] || fail "$file not installed"
  cmp -s ".toolboxes/truth_seeking_toolbox/practices/$file" "../../truth_seeking/practices/$file" || fail "installed $file differs from toolboxes/truth_seeking/practices/$file"
done

assert_no_eca

echo "PASS: truth_seeking toolbox"
