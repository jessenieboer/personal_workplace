---
name: capture-term
description: Add a new term to a project's glossary.org. Use when the user wants a word or phrase defined in the glossary.
---

# Capturing a glossary term

The glossary is `.toolboxes/glossary_toolbox/glossary.org`. Edit only that file. `GLOSSARY.md` is its ox-gfm export: leave it to Emacs and tell the user to re-export.

The scripts live in the maintain-glossary skill beside this one; run them with `bash` when they are not on `PATH`:
- [`glossary-link.sh`](../maintain-glossary/scripts/glossary-link.sh) `[--first] [--apply] <glossary.org>` reports unlinked uses of terms and aliases (and wrong `:PRIME:` values); `--apply` links them and recomputes `:PRIME:`.
- [`glossary-check.sh`](../maintain-glossary/scripts/glossary-check.sh) `<glossary.org>` prints `ok`, or one problem per line.

1. If the user gave no definition, ask for one before writing. Take the definition as the user gives it. If an existing term or alias already covers the word or phrase, stop and follow maintain-glossary instead of adding a duplicate.
2. Write the entry from [`term.org`](term.org) as a top-level heading, lowercase and singular, placed alphabetically among its siblings. In a newly seeded glossary whose only entry is the placeholder `sample term`, replace `sample term` with the new entry.
3. Link and check, as in maintain-glossary's linking and checking steps:
   - Run `glossary-link.sh --first <glossary.org>`. Link the first occurrence of each existing term or alias in the new entry, and the first occurrence of the new term or its aliases in each other entry, skipping words used in a different sense. `--apply` links every reported use; when a reported use is in a different sense, insert the links by hand instead, then run `glossary-link.sh --prime <glossary.org>`.
   - Run `glossary-check.sh <glossary.org>`. Done when it prints `ok`. On a `circular:` line, flag the cycle to the user and ask how to break it; keep the user's definition unchanged until they answer. Fix other problems and check again.
4. Confirm each captured term by name. Don't show a diff.
