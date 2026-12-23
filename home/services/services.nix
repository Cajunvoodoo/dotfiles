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

  home.packages = with pkgs; [
    xsecurelock
  ];

  services.xidlehook = {
    enable = true;

    # Reset the idle timer after waking from suspend.
    detect-sleep = true;

    # Don't lock while audio is playing.
    not-when-audio = true;
    not-when-fullscreen = true;

    # Preserve XSecureLock environment variables.
    environment = {
      XSECURELOCK_SAVER = "${saver_feh}";
      XSECURELOCK_COMPOSITE_OBSCURER = "0";
      XSECURELOCK_FONT = "TX\\\\-02";
    };

    # Lock after 5 minutes of inactivity.
    timers = [
      {
        delay = 5 * 60;
        command = "${pkgs.xsecurelock}/bin/xsecurelock";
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
