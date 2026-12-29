---
name: maintain-glossary
description: Rename, redefine, link, merge, or delete terms in a project's glossary.org. Use when changing an existing glossary term or the links between terms.
---

# Maintaining the glossary

The glossary is `.toolboxes/glossary_toolbox/glossary.org`. Edit only that file. `GLOSSARY.md` is its ox-gfm export: leave it to Emacs and tell the user to re-export. Entry fields and link format are in [`term.org`](../capture-term/term.org).

Scripts, in [`scripts/`](scripts/); run them with `bash` when they are not on `PATH`:
- [`glossary-link.sh`](scripts/glossary-link.sh) `[--first] [--apply | --prime] <glossary.org>` reports unlinked uses of terms and aliases and wrong `:PRIME:` values. `--apply` links each reported use as `[[id:<uuid>][<original wording>]]` and recomputes `:PRIME:`; `--prime` only recomputes `:PRIME:`; `--first` limits it to the first use of each target term in each entry.
- [`glossary-check.sh`](scripts/glossary-check.sh) `<glossary.org>` prints `ok`, or one problem per line.

Work on a copy or keep the diff, and edit the glossary only after the user OKs the proposal.

1. Draft the change. A rename re-places the heading alphabetically and rewords the link text that used the old name; the `:ID:` stays.
2. Link the first occurrence of each term or alias in each entry, where the word is used in the glossary sense:
   - In a newly captured or redefined entry, link the existing terms and aliases it uses.
   - For a term or alias added or renamed, link it in the other entries that use it.
   - Leave later repeats in the same entry unlinked, and leave words used in a different sense unlinked.
   - Run `glossary-link.sh --first <glossary.org>` to find candidates. `--apply --first` links every candidate; when a candidate is in a different sense, insert the links by hand instead, then run `glossary-link.sh --prime <glossary.org>`.
3. Check the affected entries for definitions that are vague or that mean the same as another term; check the whole glossary when the user asks for an audit.
4. Run `glossary-check.sh <glossary.org>`. Done when it prints `ok`. On a `circular:` line, flag the cycle to the user and ask how to break it. Fix other problems and check again.
5. Propose the checked change as a diff, with any flags from step 3. Write it only after the user OKs it.

## Deleting or merging
- **Delete:** remove or reword every link to the deleted term, then delete the entry.
- **Merge:** move the merged term's heading and aliases into the surviving term's `:ALIASES:`, point every link to the merged term at the survivor's `:ID:`, then delete the merged entry.
- Then run `glossary-link.sh --prime <glossary.org>` and steps 4 and 5.
