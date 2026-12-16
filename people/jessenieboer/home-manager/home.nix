{ config, inputs, pkgs, unstable, ... }:
{
  home = {
    homeDirectory = "/home/jessenieboer";
    packages = with pkgs; [
      go-grip
      nix-prefetch-github
      trash-cli
      inputs.devenv.packages.${pkgs.stdenv.hostPlatform.system}.devenv
    ];
    # sessionVariables = {
      #   # EDITOR = "emacs";
      # };

      # This value determines the Home Manager release that your configuration is
      # compatible with. This helps avoid breakage when a new Home Manager release
      # introduces backwards incompatible changes.
      #
      # You should not change this value, even if you update Home Manager. If you do
      # want to update the value, then make sure to first check the Home Manager
      # release notes.
      stateVersion = "26.05"; # Please read the comment before changing.
      username = "jessenieboer";
  };

  nixpkgs.config.allowUnfree = true; #for bws

  programs = {
    bash ={
      enable = true;
    };
    direnv = {
      enable = true;
      enableBashIntegration = true;
      # Trust .envrc files under these roots without `direnv allow`.
      config.whitelist.prefix = [
        "${config.home.homeDirectory}/endeavors"
        "${config.home.homeDirectory}/kingdoms" # local copy while moving to endeavors
        "${config.home.homeDirectory}/Dropbox/_kingdom_management"
      ];
    };
    git = {
      enable = true;
      package = pkgs.git;
      settings = {
        alias = {
          st = "status --short --branch";
          co = "checkout";
          lg = "log --oneline --graph --decorate";
          hist = "log --pretty=format:'%h %ad | %s%d [%an]' --graph --date=short";
        };
        github.user = "jessenieboer";
        init.defaultBranch = "master";
        pull.rebase = true;
        push.autoSetupRemote = true;
        safe.directory = "*";
        user.name = "Jesse Nieboer";
        user.email = "jessenieboer@protonmail.com";
      };
    };
  };
}
