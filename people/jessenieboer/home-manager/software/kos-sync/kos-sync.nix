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
    # The upstream script is written for `set -u` only; keep its behaviour.
    bashOptions = [
      "nounset"
      "pipefail"
    ];
    excludeShellChecks = [ "SC2015" ]; # keep kos-sync.sh identical to upstream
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
      Environment = [ "GIT_TERMINAL_PROMPT=0" ];
      ExecStart = "${lib.getExe kosSync} once ${config.home.homeDirectory}/kos_jessenieboer";
    };
  };

  systemd.user.timers.kos-sync = {
    Unit.Description = "Run kos-sync every minute";

    Timer = {
      OnBootSec = "1min";
      OnUnitActiveSec = "1min";
      Persistent = true;
    };

    Install.WantedBy = [ "timers.target" ];
  };
}
