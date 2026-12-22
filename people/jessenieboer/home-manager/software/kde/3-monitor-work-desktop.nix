# todo: plasma manager + window rules don't work great together yet
# use qdbus org.kde.KWin /KWin org.kde.KWin.queryWindowInfo to see window classes
{ config, ... }:
let
  screens = config.personal_workplace.plasma.screens;

  # A KWin rule that forces windows matching `match` onto `screen`.
  # `match` is the rule's match attrset, e.g. matchClass "emacs" // { title = "jn_left"; }.
  forceOntoScreen = description: screen: match: {
    apply.screen = {
      apply = "force";
      value = screen;
    };
    inherit description match;
  };
  matchClass = value: {
    window-class = {
      match-whole = false;
      type = "exact";
      inherit value;
    };
  };
in
{

  # Plasma screen indices for the nucbox desk (see 3-monitor-work-desktop.sh):
  # left = DP-1, center = DP-2 (primary; gets the top panel), right = HDMI-A-1
  personal_workplace.plasma.screens = {
    left = 1;
    center = 2;
    right = 0;
  };

  programs = {
    plasma = {
      window-rules = [
        # left screen
        (forceOntoScreen "brave: left" screens.left (matchClass "brave-browser"))
        (forceOntoScreen "dolphin: left" screens.left (matchClass "org.kde.dolphin"))
        (forceOntoScreen "emacs: left" screens.left (matchClass "emacs" // { title = "jn_left"; }))

        # center screen
        (forceOntoScreen "emacs: center" screens.center (matchClass "emacs" // { title = "jn_center"; }))
        (forceOntoScreen "konsole: center" screens.center (matchClass "org.kde.konsole"))

        # right screen
        (forceOntoScreen "emacs: right" screens.right (matchClass "emacs" // { title = "jn_right"; }))
        (forceOntoScreen "firefox-devedition: right" screens.right (matchClass "firefox-devedition"))
        (forceOntoScreen "grok-bot" screens.right (matchClass "grok-bot"))
      ];
    };
  };
}
