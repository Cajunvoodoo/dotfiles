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
    xss-lock
  ];

  services.screen-locker = {
    enable = true;
    inactiveInterval = 15;
    lockCmdEnv = [
      # "XSECURELOCK_FONT=TX\\-02"
      "XSECURELOCK_SAVER=${saver_feh}"
      "XSECURELOCK_COMPOSITE_OBSCURER=0"
    ];
    xss-lock.screensaverCycle = 10 * 60;
    lockCmd = "${pkgs.xss-lock}/bin/xss-lock -n ${pkgs.xsecurelock}/libexec/xsecurelock/dimmer -l -- ${pkgs.xsecurelock}/bin/xsecurelock";
  };
}
