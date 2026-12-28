{ config, lib, pkgs, ... }:
let
  kosSync = pkgs.writeShellApplication {
    name = "kos-sync";
    runtimeInputs = with pkgs; [
      coreutils
      git
      gnugrep
      gnused
      openssh
      util-linux # flock
    ];
    # The upstream script uses `set -Eu` (errtrace + nounset; no -e or pipefail); keep its behaviour.
    bashOptions = [
      "errtrace"
      "nounset"
    ];
    text = builtins.readFile ./kos-sync.sh;
  };
in
{
  home.packages = [ kosSync ];

  systemd.user.services.kos-sync = {
    Unit = {
      Description = "Sync KOS content repo ~/kos_jessenieboer with GitHub";
      After = [ "network-online.target" ];
      Wants = [ "network-online.target" ];
    };

    Service = {
      Type = "oneshot";
      Environment = [
        "GIT_TERMINAL_PROMPT=0"
        "KOS_SYNC_CONFLICT_POLICY=remote"
        ''"KOS_SYNC_COMMIT_MSG=nixos: sync"''
      ];
      ExecStart = "${lib.getExe kosSync} once ${config.home.homeDirectory}/kos_jessenieboer";
    };
  };

  systemd.user.timers.kos-sync = {
    Unit.Description = "Run kos-sync every 30 seconds";

    Timer = {
      OnActiveSec = "30s";
      OnUnitActiveSec = "30s";
      AccuracySec = "1s";
    };

    Install.WantedBy = [ "timers.target" ];
  };
}
