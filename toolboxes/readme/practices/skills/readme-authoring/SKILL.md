---
name: readme-authoring
description: Use when creating or updating a project's readme.
---
# Readme authoring

Edit `.toolboxes/readme_toolbox/readme.org`. It exports to `README.md` at the project root; never edit `README.md` directly. Keep the template's headings and tags. The readme glossary (`.toolboxes/glossary_toolbox/glossary.org`, readme_toolbox terms) defines each section.

Write tersely. Prefer bullet points.

## Sections
- **What (at top level), Why, For Whom** don't write here, for human writing only.
- **Features, Requirements, Installation, Use:** fill from reading the project.
- **Why, For Whom:** ask the user. Don't infer them from the code.
- **Details:** when Details needs more structure, add subheadings under it, before Troubleshooting.
- **Troubleshooting:** when you know a common problem and its fix, suggest the entry to the user before adding it.
- **License:** link to the project's license file. If there is none, ask the user which license to use.
- **Process:** record important instructions for developing this project as they come up
- **Important Decisions:** when a major decision comes up, ask the user whether to record it. If yes, add a brief overview of the decision and why it was made.
- **To Do, Contributing:** leave alone.
- **By Whom:** acknowledge any outside repos or help the project uses.
