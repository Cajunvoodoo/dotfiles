{
  config,
  pkgs,
  ...
}:
let
  saver_feh = pkgs.writeShellScript "saver_feh" ''
    set -euo pipefail
    IMAGE_PATH="${config.xdg.userDirs.pictures}/wallpaper.jpg"
    ${pkgs.feh}/bin/feh \
      --window-id="$XSCREENSAVER_WINDOW" \
      --xinerama-index="$XSCREENSAVER_SAVER_INDEX" \
      -F "$IMAGE_PATH"
  '';

  lock-screen = pkgs.writeShellApplication {
    name = "lock-screen";
    runtimeInputs = [ pkgs.xsecurelock ];
    text = ''
      export XSECURELOCK_SAVER="${saver_feh}"
      export XSECURELOCK_COMPOSITE_OBSCURER=0
      export XSECURELOCK_FONT="TX\\-02"
      exec xsecurelock
    '';
  };
in

{
  imports = [
    # Security
    ./gpg-agent/default.nix
    ./ssh/default.nix

    # Desktop config
    ./pasystray/default.nix
    ./blueman-applet/default.nix
    ./nm-applet/default.nix
    ## Compositor
    ./picom/default.nix

    # Music
    ./music/music.nix
  ];

  home.packages = [
    lock-screen
  ];

  services.xidlehook = {
    enable = true;

    # Reset the idle timer after waking from suspend.
    detect-sleep = true;

    # Don't lock while audio is playing.
    not-when-audio = true;
    not-when-fullscreen = true;

    # Lock after 5 minutes of inactivity.
    timers = [
      {
        delay = 5 * 60;
        command = "${lock-screen}/bin/lock-screen";
      }
    ];
  };

  # home.packages = with pkgs; [
  #   xsecurelock
  #   xss-lock
  # ];

  # services.screen-locker = {
  #   enable = true;
  #   inactiveInterval = 5;
  #   lockCmdEnv = [
  #     # "XSECURELOCK_FONT=TX\\-02"
  #     "XSECURELOCK_SAVER=${saver_feh}"
  #     "XSECURELOCK_COMPOSITE_OBSCURER=0"
  #   ];
  #   xss-lock = {
  #     screensaverCycle = 10 * 60;
  #     extraOptions = [
  #       "-n ${pkgs.xsecurelock}/libexec/xsecurelock/dimmer"
  #       "-l"
  #     ];
  #   };
  #   lockCmd = "${pkgs.xsecurelock}/bin/xsecurelock";
  #   # lockCmd = "${pkgs.xss-lock}/bin/xss-lock  -- ${pkgs.xsecurelock}/bin/xsecurelock";
  # };
}
