#!/usr/bin/env bash
# Smoke test for the glossary toolbox.
set -euo pipefail
# shellcheck source=../lib.sh
source "$(dirname "$0")/../lib.sh"

smoke_setup

smoke_enter_tty

f=.toolboxes/glossary_toolbox/glossary.org

[ -f "$f" ] || fail "glossary.org not seeded"
grep -qx '#+EXPORT_FILE_NAME: ../../GLOSSARY.md' "$f" || fail "export target is not GLOSSARY.md in the project root"
grep -q '00000000-0000-0000-0000-000000000000' "$f" && fail "placeholder ID not replaced"
grep -Eq '^:ID: +[0-9a-f]{8}-[0-9a-f]{4}-' "$f" || fail "seeded term lacks a UUID"
out=$(devenv shell -- glossary-check "$f" 2>&1) || fail "glossary-check on seeded glossary: $out"
grep -q '✔ glossary toolbox available' "$log" || fail "announce line not printed under a tty"

# The glossary skills are installed under the toolbox folder and match the source.
for skill in skills/capture-term/SKILL.md skills/capture-term/term.org skills/maintain-glossary/SKILL.md; do
	[ -f ".toolboxes/glossary_toolbox/practices/$skill" ] || fail "$skill not installed"
	cmp -s ".toolboxes/glossary_toolbox/practices/$skill" "../../glossary/practices/$skill" || fail "installed $skill differs from toolboxes/glossary/practices/$skill"
done

# glossary.org is user-edited: the toolbox must not ignore its own folder.
repo=$(mktemp -d)
smoke_cleanup_paths+=("$repo")
cp -r --no-preserve=mode .toolboxes "$repo/"
git -C "$repo" init -q
[ ! -e .toolboxes/glossary_toolbox/.gitignore ] || fail "glossary_toolbox wrote a .gitignore"
git -C "$repo" check-ignore -q .toolboxes/glossary_toolbox/glossary.org && fail "glossary.org is ignored"
grep -qF '.toolboxes/glossary_toolbox/glossary.org' <<< "$(git -C "$repo" status --porcelain -uall)" || fail "glossary.org not visible to git"

# A second entry must keep the user's edits.
echo "* my term" >> "$f"
devenv shell -- true >/dev/null 2>&1
grep -qx '\* my term' "$f" || fail "re-entry overwrote glossary.org"

assert_no_eca

echo "PASS: glossary toolbox"
