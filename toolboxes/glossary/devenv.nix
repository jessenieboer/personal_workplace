{ config, pkgs, ... }:
let
  tt = import ../_lib/toolbox_tasks.nix { inherit config pkgs; };
  # The scripts live in the maintain-glossary skill so installed skills carry them.
  scripts = ./practices/skills/maintain-glossary/scripts;
  glossaryCheck = pkgs.writeShellApplication {
    name = "glossary-check";
    runtimeInputs = with pkgs; [ gawk ];
    text = builtins.readFile "${scripts}/glossary-check.sh";
  };
  glossaryLink = pkgs.writeShellApplication {
    name = "glossary-link";
    runtimeInputs = with pkgs; [ gawk coreutils ];
    text = builtins.readFile "${scripts}/glossary-link.sh";
  };
in
{
  config = {
    packages = [
      glossaryCheck
      glossaryLink
    ];

    enterShell = ''
      ${tt.announce "glossary"}
    '';

    # glossary.org is user-edited, so the folder stays visible to git.
    # Exporting it with ox-gfm writes GLOSSARY.md to the project root.
    tasks = tt.seed {
      name = "glossary"; task = "copy_glossary_template";
      src = ./templates/glossary.org; dest = ".toolboxes/glossary_toolbox/glossary.org";
      postExec = ''sed -i "s/00000000-0000-0000-0000-000000000000/$(cat /proc/sys/kernel/random/uuid)/" "$dest"'';
    }
      // tt.practices { name = "glossary"; local = ./practices; };
  };
}
