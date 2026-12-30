{
  config,
  lib,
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

  # Lock the screen when suspending/hibernating, as xidlehook doesn't handle lid
  # closing properly.
  systemd.user.services.xss-lock = {
    Unit = {
      Description = "Lock the screen before sleep";
      After = [ "graphical-session.target" ];
      PartOf = [ "graphical-session.target" ];
    };
    Service = {
      ExecStart = lib.concatStringsSep " " [
        "${pkgs.xss-lock}/bin/xss-lock"
        "--session \${XDG_SESSION_ID}"
        "--transfer-sleep-lock"
        "--"
        (lib.getExe lock-screen)
      ];
      Restart = "always";
    };
    Install.WantedBy = [ "graphical-session.target" ];
  };
}
