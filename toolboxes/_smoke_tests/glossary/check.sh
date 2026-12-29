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
skills=.toolboxes/glossary_toolbox/practices/skills
for skill in capture-term/SKILL.md capture-term/term.org maintain-glossary/SKILL.md \
	maintain-glossary/scripts/glossary-check.sh maintain-glossary/scripts/glossary-link.sh; do
	[ -f "$skills/$skill" ] || fail "$skill not installed"
	cmp -s "$skills/$skill" "../../glossary/practices/skills/$skill" || fail "installed $skill differs from toolboxes/glossary/practices/skills/$skill"
done
grep -q 'false when the entry contains any \[\[id:...\]\] link' "$skills/capture-term/term.org" || fail "term.org PRIME comment does not count all entry links"

# The bundled scripts run directly (with bash, as outside devenv) and from the devenv shell.
src=../../glossary/practices/skills/maintain-glossary/scripts
work=$(mktemp -d)
smoke_cleanup_paths+=("$work")
cat >"$work/glossary.org" <<'EOF'
#+title: Glossary

* bot
:PROPERTIES:
:ID:       11111111-1111-1111-1111-111111111111
:ALIASES:  bots
:CONTEXT:  smoke
:PRIME:    true
:END:
An AI agent.

* important decision
:PROPERTIES:
:ID:       33333333-3333-3333-3333-333333333333
:ALIASES:  "important decisions"
:CONTEXT:  smoke
:PRIME:    true
:END:
A major choice made by bots.

* term
:PROPERTIES:
:ID:       44444444-4444-4444-4444-444444444444
:ALIASES:  terms
:CONTEXT:  smoke
:PRIME:    true
:END:
A word. A bot makes important decisions; bots repeat a bot.

See also: bot
EOF
cp "$work/glossary.org" "$work/direct.org"
out=$(bash "$src/glossary-link.sh" --first "$work/direct.org") || fail "glossary-link.sh report failed: $out"
grep -q 'unlinked "bot" -> bot' <<<"$out" || fail "glossary-link.sh did not report an unlinked use: $out"
cmp -s "$work/glossary.org" "$work/direct.org" || fail "glossary-link.sh report modified the file"
bash "$src/glossary-link.sh" --apply "$work/direct.org" || fail "glossary-link.sh --apply failed"
grep -qF 'A [[id:11111111-1111-1111-1111-111111111111][bot]] makes [[id:33333333-3333-3333-3333-333333333333][important decisions]]; [[id:11111111-1111-1111-1111-111111111111][bots]] repeat a [[id:11111111-1111-1111-1111-111111111111][bot]].' "$work/direct.org" \
	|| fail "glossary-link.sh --apply linked wrongly"
grep -qF 'See also: [[id:11111111-1111-1111-1111-111111111111][bot]]' "$work/direct.org" || fail "glossary-link.sh did not link See also"
out=$(bash "$src/glossary-check.sh" "$work/direct.org" 2>&1) || fail "glossary-check.sh after linking: $out"
[ "$out" = ok ] || fail "glossary-check.sh after linking printed: $out"
cp "$work/glossary.org" "$work/devenv.org"
devenv shell -- glossary-link --apply "$work/devenv.org" >/dev/null || fail "devenv glossary-link --apply failed"
out=$(devenv shell -- glossary-check "$work/devenv.org" 2>&1) || fail "devenv glossary-check after linking: $out"
[ "$(tail -n1 <<<"$out")" = ok ] || fail "devenv glossary-check after linking printed: $out"
grep -qF 'See also: [[id:11111111-1111-1111-1111-111111111111][bot]]' "$work/devenv.org" || fail "devenv glossary-link did not link See also"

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
