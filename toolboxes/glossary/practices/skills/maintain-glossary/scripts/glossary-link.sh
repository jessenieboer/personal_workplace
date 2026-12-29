#!/usr/bin/env bash
# Find unlinked uses of glossary terms and aliases, and recompute :PRIME:.
# Companion to glossary-check.sh; see the capture-term and maintain-glossary skills.
#
# Usage: glossary-link.sh [--apply] [--prime] [--first] <glossary.org>
#   default   report each unlinked use and each :PRIME: value that is wrong; write nothing
#   --apply   link each reported use as [[id:<uuid>][<original wording>]], then recompute :PRIME:
#   --prime   only recompute :PRIME: (true when the entry has no [[id:...]] link, false otherwise)
#   --first   consider only the first unlinked use of each target term in each entry
#
# A use is a whole-word, case-insensitive match of another entry's heading or
# alias in an entry's body. Headings, :PROPERTIES: drawers, comment lines, and
# existing [[...]] links are skipped, and an entry never links itself. At each
# position the longest matching name wins, so a multi-word alias beats a
# single word inside it. Exit 0 on success, 2 on a usage or file error.

set -euo pipefail

mode=report
first=0
file=
for arg in "$@"; do
	case $arg in
	--apply) mode=apply ;;
	--prime) mode=prime ;;
	--first) first=1 ;;
	-h | --help)
		sed -n '2,15p' "$0" | sed 's/^# \{0,1\}//'
		exit 0
		;;
	-*)
		echo "glossary-link: unknown option $arg" >&2
		exit 2
		;;
	*)
		if [ -n "$file" ]; then
			echo "usage: glossary-link.sh [--apply] [--prime] [--first] <glossary.org>" >&2
			exit 2
		fi
		file=$arg
		;;
	esac
done
if [ -z "$file" ]; then
	echo "usage: glossary-link.sh [--apply] [--prime] [--first] <glossary.org>" >&2
	exit 2
fi
if [ ! -f "$file" ] || [ ! -r "$file" ]; then
	echo "glossary-link: cannot read $file" >&2
	exit 2
fi
if [ "$mode" = prime ] && [ "$first" = 1 ]; then
	echo "glossary-link: --first has no effect with --prime" >&2
	exit 2
fi
if [ "$mode" != report ] && [ ! -w "$file" ]; then
	echo "glossary-link: cannot write $file" >&2
	exit 2
fi

tmp=
trap 'if [ -n "$tmp" ]; then rm -f "$tmp"; fi' EXIT

run_awk() {
	awk -v mode="$mode" -v first="$first" '
# Split an ALIASES value (space-separated, multi-word ones in double quotes).
function aliases(s, j,    a) {
	while (s != "") {
		sub(/^[ \t]+/, "", s)
		if (s == "") break
		if (substr(s, 1, 1) == "\"") {
			s = substr(s, 2)
			if (index(s, "\"")) { a = substr(s, 1, index(s, "\"") - 1); s = substr(s, index(s, "\"") + 1) }
			else { a = s; s = "" }
		} else {
			match(s, /^[^ \t]+/)
			a = substr(s, 1, RLENGTH); s = substr(s, RLENGTH + 1)
		}
		if (a != "") addname(a, j)
	}
}
function addname(nm, j) {
	nn++
	names[nn] = tolower(nm)
	nowner[nn] = j
}
function isword(c) { return c ~ /[[:alnum:]_]/ }
# Longest name matching body at position p for entry e; sets mlen. 0 if none.
function best(body, p, e,    k, L, cand, before, after) {
	for (k = 1; k <= nn; k++) {
		if (nowner[k] == e) continue
		L = length(names[k])
		if (p + L - 1 > length(body)) continue
		cand = tolower(substr(body, p, L))
		if (cand != names[k]) continue
		before = (p > 1) ? substr(body, p - 1, 1) : ""
		after = substr(body, p + L, 1)
		if (before != "" && isword(before)) continue
		if (after != "" && isword(after)) continue
		mlen = L
		return k
	}
	return 0
}
# Scan one body line. Marks link spans so they are skipped; records matches.
function scan(e, ln,    body, i, c, inlink, k, p) {
	body = text[ln]
	inlink = 0
	p = 1
	while (p <= length(body)) {
		c = substr(body, p, 2)
		if (!inlink && c == "[[") { inlink = 1; p += 2; continue }
		if (inlink && c == "]]") { inlink = 0; p += 2; continue }
		if (inlink) { p++; continue }
		k = best(body, p, e)
		if (k) {
			nm++
			mln[nm] = ln; mpos[nm] = p; mlen_[nm] = mlen; mname[nm] = k; mentry[nm] = e
			p += mlen
			continue
		}
		p++
	}
}
function idof(j,    s) {
	s = id[j]
	return s
}
{ lines[NR] = $0 }

END {
	# Split into entries. Entry e owns lines estart[e]..eend[e].
	n = 0
	for (i = 1; i <= NR; i++) {
		if (lines[i] ~ /^\* /) {
			n++
			estart[n] = i
			if (n > 1) eend[n - 1] = i - 1
			heads[n] = substr(lines[i], 3)
		}
		text[i] = lines[i]
	}
	if (n > 0) eend[n] = NR
	for (e = 1; e <= n; e++) {
		indrawer = 0
		for (i = estart[e] + 1; i <= eend[e]; i++) {
			l = lines[i]
			if (l ~ /^[ \t]*:PROPERTIES:[ \t]*$/) { indrawer = 1; continue }
			if (indrawer) {
				if (l ~ /^:ID:[ \t]+/) { s = l; sub(/^:ID:[ \t]+/, "", s); sub(/[ \t\r]+$/, "", s); id[e] = s }
				if (l ~ /^:ALIASES:/) { s = l; sub(/^:ALIASES:[ \t]*/, "", s); al[e] = s }
				if (l ~ /^:PRIME:/) primeat[e] = i
				if (l ~ /^[ \t]*:END:[ \t]*$/) indrawer = 0
				continue
			}
		}
	}
	for (e = 1; e <= n; e++) {
		addname(heads[e], e)
		aliases(al[e], e)
	}
	# Sort names longest first (insertion sort; glossaries are small).
	for (i = 2; i <= nn; i++) {
		for (j = i; j > 1 && length(names[j]) > length(names[j - 1]); j--) {
			t = names[j]; names[j] = names[j - 1]; names[j - 1] = t
			t = nowner[j]; nowner[j] = nowner[j - 1]; nowner[j - 1] = t
		}
	}
	# Find matches in body lines.
	for (e = 1; e <= n; e++) {
		indrawer = 0
		seen = 0
		for (i = estart[e] + 1; i <= eend[e]; i++) {
			l = lines[i]
			if (!seen && l ~ /^[ \t]*:PROPERTIES:[ \t]*$/) { indrawer = 1; continue }
			if (indrawer) { if (l ~ /^[ \t]*:END:[ \t]*$/) { indrawer = 0; seen = 1 } ; continue }
			if (l ~ /^\*+ / || l ~ /^[ \t]*#/) continue
			scan(e, i)
		}
	}
	# --first: keep only the first match per entry and target term.
	if (first == 1) {
		kept = 0
		for (m = 1; m <= nm; m++) {
			key = mentry[m] SUBSEP nowner[mname[m]]
			if (key in seenkey) continue
			seenkey[key] = 1
			kept++
			mln[kept] = mln[m]; mpos[kept] = mpos[m]; mlen_[kept] = mlen_[m]
			mname[kept] = mname[m]; mentry[kept] = mentry[m]
		}
		nm = kept
	}
	if (mode == "report") {
		for (m = 1; m <= nm; m++) {
			e = mentry[m]
			w = substr(text[mln[m]], mpos[m], mlen_[m])
			printf "%s:%d: unlinked \"%s\" -> %s\n", FILENAME_IN, mln[m], w, heads[nowner[mname[m]]]
		}
	}
	# Apply links from the end of each line backwards so positions hold.
	if (mode == "apply") {
		for (m = nm; m >= 1; m--) {
			ln = mln[m]
			w = substr(lines[ln], mpos[m], mlen_[m])
			lines[ln] = substr(lines[ln], 1, mpos[m] - 1) "[[id:" idof(nowner[mname[m]]) "][" w "]]" substr(lines[ln], mpos[m] + mlen_[m])
		}
	}
	# :PRIME: from the count of [[id: links in the whole entry.
	for (e = 1; e <= n; e++) {
		cnt = 0
		for (i = estart[e] + 1; i <= eend[e]; i++) {
			s = lines[i]
			while (match(s, /\[\[id:/)) { cnt++; s = substr(s, RSTART + 5) }
		}
		want = (cnt > 0) ? "false" : "true"
		if (!(e in primeat)) {
			printf "%s: %s: no PRIME line\n", FILENAME_IN, heads[e]
			continue
		}
		s = lines[primeat[e]]
		cur = s; sub(/^:PRIME:[ \t]*/, "", cur); sub(/[ \t\r]+$/, "", cur)
		if (cur == want) continue
		if (mode == "report")
			printf "%s:%d: PRIME %s -> %s (%s)\n", FILENAME_IN, primeat[e], cur, want, heads[e]
		else {
			# keep the original spacing before the value
			prefix = lines[primeat[e]]
			match(prefix, /^:PRIME:[ \t]*/)
			lines[primeat[e]] = substr(prefix, 1, RLENGTH) want
		}
	}
	if (mode != "report") {
		for (i = 1; i <= NR; i++) print lines[i]
	}
}
' FILENAME_IN="$file" "$file"
}

if [ "$mode" = report ]; then
	run_awk
	exit 0
fi

tmp=$(mktemp "$(dirname "$file")/.glossary-link.XXXXXX")
run_awk >"$tmp"
chmod --reference="$file" "$tmp" 2>/dev/null || true
mv "$tmp" "$file"
tmp=
