---
name: readme-authoring
description: Use when creating or updating a project's readme.
---
# Readme authoring

Edit `.toolboxes/readme_toolbox/readme.org`, never `README.md` directly. [`references/GLOSSARY.md`](references/GLOSSARY.md) defines each section.

If `.toolboxes/readme_toolbox/readme.org` does not exist, look in the project's `devenv.yaml` for an import of `/toolboxes/readme` or `/toolboxes/standard_project`. If one is imported, tell the user to run `devenv shell` in the project root to seed it; otherwise tell the user the project does not import the readme toolbox. Stop there until the file exists.

Write tersely. Prefer bullet points.

## Structure
- **Title:** replace both template placeholders, `#+TITLE: Title` and `#+html: <h1 align="center">Title</h1>`, with the project's title.
- **Headings and tags:** keep the headings and tags already in the file.

## Sections
- **What (at top level), Why, For Whom** don't write here, for human writing only.
- **Features, Requirements, Installation, Use:** fill from reading the project.
- **Details:** when Details needs more structure, add subheadings under it, before Troubleshooting.
- **Troubleshooting:** when you know a common problem and its fix, suggest the entry to the user before adding it.
- **License:** link to the project's license file, with a path relative to `readme.org`. A `LICENSE` at the project root is `[[file:../../LICENSE][MIT]]`; keep an existing license link as it is. If there is no license file, ask the user which license to use.
- **Process:** record important rules and processes for developing this project as they come up.
- **Important Decisions:** when a major decision comes up, ask the user whether to record it. If yes, add a brief overview of the decision and why it was made.
- **To Do, Contributing:** leave alone.
- **By Whom:** acknowledge any outside repos or help the project uses.

## Export
After editing, export `.toolboxes/readme_toolbox/readme.org` to `README.md` with Emacs `ox-gfm`:

```bash
emacs --batch --eval '(progn (require '\''org) (require '\''ox-gfm) (with-current-buffer (find-file-noselect ".toolboxes/readme_toolbox/readme.org") (org-gfm-export-to-markdown)))'
```

If `emacs` or `ox-gfm` is unavailable in the current environment, tell the user to re-export `readme.org` to `README.md` in Emacs.
