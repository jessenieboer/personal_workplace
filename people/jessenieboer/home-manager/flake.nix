{
  description = "Home Manager configuration of jessenieboer";

  inputs = {
    # ai-labs-claude-skills = {
    #   url = "github:ailabs-393/ai-labs-claude-skills/1a12bc7aadcc7b211f77a7455db454b77a71f827";
    #   flake = false; # provenance only for software/grok-bot/practices/skills/finance-manager, not wired into outputs
    # };
    devenv.url = "github:cachix/devenv"; # main branch
    emacs-overlay = {
      inputs.nixpkgs.follows = "nixpkgs";
      url = "github:nix-community/emacs-overlay";
    };
    grok-bot = {
      url = "github:jordangarrison/grok-bot-flake";
      inputs.nixpkgs.follows = "nixpkgs-unstable";
    };
    home-manager = {
      inputs.nixpkgs.follows = "nixpkgs";
      url = "github:nix-community/home-manager/release-26.05";
    };
    nix-flatpak.url = "github:gmodena/nix-flatpak"; # for boosteroid
    nixpkgs.url = "github:nixos/nixpkgs/nixos-26.05";
    nixpkgs-unstable.url = "github:nixos/nixpkgs/nixos-unstable";
    plasma-manager = {
      url = "github:nix-community/plasma-manager";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.home-manager.follows = "home-manager";
    };
    sanyuan-skills = {
      url = "github:sanyuan0704/sanyuan-skills";
      flake = false; # provenance only for software/grok-bot/practices/skills/sigma, not wired into outputs
    };
    voxtype = {
      inputs.nixpkgs.follows = "nixpkgs";
      url = "github:peteonrails/voxtype/v1.0.0-rc4";
    };
  };

  outputs =
    inputs@{
      emacs-overlay,
      home-manager,
      nix-flatpak,
      nixpkgs,
      plasma-manager,
      ...
    }:
    let
      pkgs = import nixpkgs {
        inherit system;
        config.allowUnfree = false;
      };
      system = "x86_64-linux";
      unstable = import inputs.nixpkgs-unstable {
        inherit system;
        config.allowUnfree = false;  
      };
    in
    {
      homeConfigurations."jessenieboer@laptop" = home-manager.lib.homeManagerConfiguration {
        inherit pkgs;
        modules = [
          ./home.nix
          ./security.nix
          ./software/boosteroid/boosteroid.nix
          ./software/brave/brave.nix
          ./software/docker/docker.nix
          ./software/emacs/emacs.nix
          ./software/firefox/firefox.nix
          ./software/grok-bot/grok-bot.nix
          ./software/kde/1-monitor-desktop.nix
          ./software/kde/plasma.nix
          ./software/kde/programs.nix
          ./software/kos-sync/kos-sync.nix
          ./software/libreoffice/libreoffice.nix
          # ./software/maestral/maestral.nix
          ./software/opencode/opencode.nix
        ];
        extraSpecialArgs = {
          inherit inputs;
          inherit unstable;
        }; 
      };
      # monitor layout: laptop imports 1-monitor-desktop.nix, nucbox 3-monitor-work-desktop.nix
      homeConfigurations."jessenieboer@nucbox" = home-manager.lib.homeManagerConfiguration {
        inherit pkgs;
        modules = [
          ./home.nix
          ./security.nix
          ./software/boosteroid/boosteroid.nix
          ./software/brave/brave.nix
          ./software/docker/docker.nix
          ./software/emacs/emacs.nix
          ./software/firefox/firefox.nix
          ./software/grok-bot/grok-bot.nix
          ./software/kde/3-monitor-work-desktop.nix
          ./software/kde/plasma.nix
          ./software/kde/programs.nix
          ./software/kos-sync/kos-sync.nix
          ./software/libreoffice/libreoffice.nix
          # ./software/maestral/maestral.nix
          ./software/opencode/opencode.nix
          ./software/voxtype/voxtype.nix
        ];
        extraSpecialArgs = {
          inherit inputs;
          inherit unstable;
        }; 
      };
    };
}
