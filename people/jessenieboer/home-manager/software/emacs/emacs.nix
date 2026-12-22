{ config, lib, pkgs, unstable, ... }: {

  home = {
    packages = with pkgs; [
      nerd-fonts.hack
      mupdf # mutool: DocView renders PDF pages (.docx via soffice)
      pandoc # my-docx-view-as-org
      source-code-pro
    ];
    sessionVariables = {
      EMACS_CONFIG_HOME = "${config.xdg.configHome}/emacs";
    };
  };

  programs.emacs = {
    enable = true;
    package = pkgs.emacs-pgtk;
    extraPackages = epkgs: with epkgs;
    let
      buffer-focus-hook = epkgs.trivialBuild {
        pname = "buffer-focus-hook";
	      version = "0.1";
	      src = pkgs.fetchFromGitHub {
	        owner = "mschuldt";
	        repo = "buffer-focus-hook";
	        rev = "4d71bb464b2c04c1a8b8f58cc6073f07e3824d09";
	        hash = "sha256-5JVSzquPQ2Lms9mMn7zbrHa9EjxzM+K34y97pjuyIZ8=";
	      };
	      meta = {
	        description = "Buffer focus hooks for emacs";
	        homepage = "https://github.com/mschuldt/buffer-focus-hook";
	        license = pkgs.lib.licenses.gpl3Plus;
	      };
      };
    in [
      apheleia
      buffer-focus-hook
      cape
      consult
      corfu
      default-text-scale
      dirvish
      eat
      eca
      envrc
      feature-mode
      flycheck
      flycheck-posframe
      forge
      golden-ratio
      grip-mode
      unstable.emacsPackages.gptel
      unstable.emacsPackages.gptel-agent
      htmlize
      impatient-mode
      lsp-mode
      lsp-pyright
      lsp-ui
      magit
      major-mode-hydra
      marginalia
      markdown-mode
      mcp
      nix-mode
      orderless
      org
      org-tidy
      origami
      ox-gfm
      popper
      python-pytest
      racket-mode
      solarized-theme
      undo-fu
      unstable.emacsPackages.easysession
      vertico
      windswap
    ];
  };

  systemd.user.services.emacs = {
    Unit = {
      Description = "Emacs text editor";
      After = [ "graphical-session.target" "plasma-kwin_wayland.service" ];
      Wants = [ "graphical-session.target" ];
    };

    Service = {
      Type = "simple";
      ExecStart = "${config.programs.emacs.finalPackage}/bin/emacs --fg-daemon";
      ExecStartPre = "${pkgs.coreutils}/bin/sleep 4";
      ExecStop = "${config.programs.emacs.finalPackage}/bin/emacsclient --eval '(kill-emacs)'";
      Restart = "on-failure";
      RestartSec = 2;
    };

    Install = {
      WantedBy = [ "graphical-session.target" ];
    };
  };

  xdg.configFile."emacs" = {
    recursive = true;
    source = ./config;
  };

  # Starting Emacs: ALWAYS go through emacs.service (above). Never let a desktop
  # entry run "emacsclient --alternate-editor=" or plain "emacs": with no server
  # running that spawns a standalone daemon holding the socket, and emacs.service
  # then fails "Unable to start the daemon" and restart-loops, burning ~100% CPU
  # and ~2.6GB loading the config each time (seen 2026-12-15, 62 restarts).
  # So every entry below first starts emacs.service, waits for the server, and
  # uses "emacsclient -a false" so it can never fall back to starting a daemon.
  # These entries land in ~/.local/share/applications and so override the
  # same-named ones shipped in the emacs package (menu, mimeapps, panel pins).
  xdg.desktopEntries =
    let
      emacs = config.programs.emacs.finalPackage;
      emacsclient = "${emacs}/bin/emacsclient";
      systemctl = config.systemd.user.systemctlPath;

      # Start emacs.service if needed and wait (up to ~2 min) for its server socket.
      ensureServer = pkgs.writeShellScript "emacs-ensure-server" ''
        ${systemctl} --user start emacs.service || exit 1
        for _ in $(${pkgs.coreutils}/bin/seq 120); do
          ${emacsclient} -a false --eval t >/dev/null 2>&1 && exit 0
          ${pkgs.coreutils}/bin/sleep 1
        done
        echo "emacs.service did not come up; see: journalctl --user -u emacs.service" >&2
        exit 1
      '';

      # Open files in an existing frame, or a new frame when launched bare.
      openFrame = pkgs.writeShellScript "emacs-open" ''
        ${ensureServer} || exit 1
        if [ "$#" -gt 0 ]; then
          exec ${emacsclient} -a false --reuse-frame "$@"
        else
          exec ${emacsclient} -a false --create-frame
        fi
      '';

      openMailto = pkgs.writeShellScript "emacs-mailto" ''
        ${ensureServer} || exit 1
        exec ${emacsclient} -a false --create-frame \
          --eval '(message-mailto (pop server-eval-args-left))' "$@"
      '';
    in {
      # The one visible Emacs entry (menu, file associations, org-protocol).
      emacsclient = {
        name = "Emacs";
        genericName = "Text Editor";
        comment = "Edit text";
        exec = "${openFrame} %F";
        icon = "emacs";
        terminal = false;
        startupNotify = true;
        categories = [ "Development" "TextEditor" ];
        mimeType = [
          "text/english" "text/plain" "text/x-makefile" "text/x-c++hdr"
          "text/x-c++src" "text/x-chdr" "text/x-csrc" "text/x-java" "text/x-moc"
          "text/x-pascal" "text/x-tcl" "text/x-tex" "application/x-shellscript"
          "text/x-c" "text/x-c++" "x-scheme-handler/org-protocol"
        ];
        settings = {
          StartupWMClass = "Emacs";
          Keywords = "emacsclient;";
        };
      };

      # Hidden: a standalone emacs would run outside emacs.service (see above).
      emacs = {
        name = "Emacs (standalone, unused)";
        exec = "${emacs}/bin/emacs %F";
        icon = "emacs";
        noDisplay = true;
      };

      emacsclient-mail = {
        name = "Emacs (Mail, Client)";
        exec = "${openMailto} %u";
        icon = "emacs";
        noDisplay = true;
        mimeType = [ "x-scheme-handler/mailto" ];
      };

      emacs-mail = {
        name = "Emacs (Mail, standalone, unused)";
        exec = "${emacs}/bin/emacs -f message-mailto %u";
        icon = "emacs";
        noDisplay = true;
      };
    };
}
