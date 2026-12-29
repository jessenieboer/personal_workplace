{ config, lib, pkgs, ... }:
let
  tt = import ../_lib/toolbox_tasks.nix { inherit config pkgs; };
  inReadmeToolbox =
    lib.hasSuffix "/toolboxes/readme" config.devenv.root
    && builtins.pathExists "${config.devenv.root}/practices/skills/readme-authoring/SKILL.md";
in
{
  config = {
    enterShell = ''
      ${tt.announce "readme"}
    '';

    # readme.org is user-edited, so the folder stays visible to git.
    tasks = tt.seed {
      name = "readme"; task = "copy_readme_template";
      src = ./templates/readme.org; dest = ".toolboxes/readme_toolbox/readme.org";
    }
    // tt.practices {
      name = "readme";
      local = ./practices;
      extra = {
        "skills/readme-authoring/references/GLOSSARY.md" = ./GLOSSARY.md;
      };
    }
    // lib.optionalAttrs inReadmeToolbox (tt.refresh {
      name = "readme";
      task = "refresh_glossary_reference";
      src = ./GLOSSARY.md;
      dest = "practices/skills/readme-authoring/references/GLOSSARY.md";
      description = "Refresh readme-authoring references/GLOSSARY.md from GLOSSARY.md";
    });
  };
}
