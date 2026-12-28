{ config, pkgs, ... }:
let
  tt = import ../_lib/toolbox_tasks.nix { inherit config pkgs; };
in
{
  config = {
    enterShell = ''
      ${tt.announce "truth_seeking"}
    '';

    tasks = tt.practices { name = "truth_seeking"; local = ./practices; };
  };
}
