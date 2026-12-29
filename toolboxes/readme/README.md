<h1 align="center">Readme Toolbox</h1>

<p align="center">Tools, settings, templates and instructions for writing readmes</p>


# What

Write Readmes with a consistent, useful structure. Keep them up-to-date with AI; humans write top-level What, Why, and For Whom.


## Features

-   Seeds `.toolboxes/readme_toolbox/readme.org` once from `templates/readme.org`
-   Mirrors `practices/` read-only into `.toolboxes/readme_toolbox/practices/`:
    -   `skills/readme-authoring/SKILL.md`
    -   `skills/readme-authoring/references/GLOSSARY.md` (copied from `GLOSSARY.md`)
    -   `LIBRARIAN.md`, which lists `readme-authoring` for Librarian to install


# Why


# How


## Requirements

-   devenv (with direnv)
-   Emacs with ox-gfm, to export the readme


## Installation

-   Add the toolbox to the project's `devenv.yaml` imports:
    
    ```yaml
    imports:
      - /toolboxes/readme
    ```
-   Projects outside this repo:
    
    ```yaml
    inputs:
      personal_workplace:
        flake: false
        url: github:jessenieboer/personal_workplace/jn
    
    imports:
      - personal_workplace/toolboxes/readme
    ```
-   Enter the shell (`devenv shell` or direnv) to seed and mirror the files


## Use

-   Edit `.toolboxes/readme_toolbox/readme.org`
-   Export it to `README.md` at the project root with Emacs ox-gfm (`readme-authoring` runs this automatically after editing)


### Details

-   Follow the readme-authoring skill in `.toolboxes/readme_toolbox/practices/skills/readme-authoring/`
-   The seeded `readme.org` is the project's own: it is never overwritten, so edit and commit it
-   The practices mirror is read-only and refreshed on every shell entry; edit `practices/` in the toolbox instead
-   `.toolboxes/*/practices/` is ignored by git in consumers

-   Troubleshooting

-   License

    [MIT](../../LICENSE)
