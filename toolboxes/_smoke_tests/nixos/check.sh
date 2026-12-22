#!/usr/bin/env bash
# Smoke test for the nixos toolbox.
set -euo pipefail
# shellcheck source=../lib.sh
source "$(dirname "$0")/../lib.sh"

smoke_setup

smoke_enter_tty

practices=.toolboxes/nixos_toolbox/practices
lib=$practices/LIBRARIAN.md

[ -f "$lib" ] || fail "LIBRARIAN.md missing from the mirror"
cmp -s "$lib" ../../nixos/practices/LIBRARIAN.md || fail "installed LIBRARIAN.md differs from source"
for url in \
  'devenv: https://github.com/h0rv/agent-skills/tree/main/devenv' \
  'nix-best-practices: https://github.com/alleneubank/claude-code/tree/main/.claude/skills/nix-best-practices' \
  'nixos-best-practices: https://github.com/lihaoze123/my-claude-code/tree/main/skills/nixos-best-practices' \
  'nix-ecosystem: https://github.com/takeokunn/nixos-configuration/tree/9cb3a384dcc8395017aec99d3617a3f03e618773/home-manager/ai-tools/agent-skills/skills/nix-ecosystem'
do
  grep -qxF "$url" "$lib" || fail "LIBRARIAN.md missing $url"
done
[ -f .toolboxes/bash_toolbox/practices/skills/bash-scripting/SKILL.md ] || fail "bash toolbox not imported"
[ -f "$practices/skills/nix-bash-scripts/SKILL.md" ] || fail "nix-bash-scripts skill missing"
grep -q '✔ nixos toolbox available' "$log" || fail "announce line not printed under a tty"

assert_no_eca

echo "PASS: nixos toolbox"
