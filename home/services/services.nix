{
  config,
  pkgs,
  ...
}:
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
    xscreensaver
    xss-lock
  ];

  services.xscreensaver = {
    enable = true;
    settings = {
      lock = true;
      mode = "one";
      selected = "0";
      imageDirectory = "~/Pictures/slideshow/";
      # ${pkgs.xscreensaver}/libexec/xscreensaver/glslideshow --root --delay 0 --transition 0 --fade 0 --pan 0 --duration 99999999 --zoom 100 --letterbox --fps
      programs = ''
        \
               glslideshow --root --zoom 100 --pan 0 --fade 0 --delay 2000000 --transition 0 --duration 99999999 --letterbox
      '';
    };
  };

  # I can't for the life of me get xscreensaver to respect the above config. So
  # just use this instead.
  home.file = {
    ".xscreensaver" = {
      text = ''
        timeout:  0:10:00
        cycle:    0:10:00
        lock:    True
        lockTimeout:  0:00:00
        passwdTimeout:  0:00:30
        visualID:  default
        installColormap:    True
        verbose:  True
        splash:    True
        splashDuration:  0:00:05
        demoCommand:  xscreensaver-settings
        nice:    10
        fade:    True
        unfade:    True
        fadeSeconds:  0:00:03
        ignoreUninstalledPrograms:False
        dpmsEnabled:  False
        dpmsQuickOff:  False
        dpmsStandby:  0:05:00
        dpmsSuspend:  0:20:00
        dpmsOff:  0:00:00
        grabDesktopImages:  False
        grabVideoFrames:    False
        chooseRandomImages: False
        imageDirectory:  ~/Pictures/slideshow/

        mode:    one
        selected:  0

        textMode:  url
        textLiteral:  XScreenSaver
        textFile:
        textProgram:  fortune
        textURL:  https://en.wikipedia.org/w/index.php?title=Special:NewPages&feed=rss
        dialogTheme:  default
        settingsGeom:  0,24 846,339

        programs:                      \
        - GL:  glslideshow --root --zoom 100        \
                  --pan 0 --fade 0 --delay 500000 --fps --transition 0 --duration 99999999 --letterbox        \n\

        pointerHysteresis:  10
        authWarningSlack:   20
      '';
    };
  };

  services.screen-locker = {
    enable = true;
    xautolock.enable = true;
    # This uses xscreensaver as the locking program.
    lockCmd = "${pkgs.xss-lock}/bin/xss-lock -- ${pkgs.xscreensaver}/bin/xscreensaver-command --lock &";
    # TODO I would like to use xsecurelock instead of xscreensaver, but this is
    # a later task.
    # lockCmd = "${pkgs.xss-lock}/bin/xss-lock -- ${pkgs.xsecurelock}/bin/xscreensaver-command --lock &";
  };

  services.betterlockscreen.enable = false;
}
