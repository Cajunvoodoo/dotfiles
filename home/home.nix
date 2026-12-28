{
  pkgs,
  inputs,
  ...
}:
rec {
  imports = [
    ./programs/programs.nix
    ./services/services.nix
  ];

  xdg.userDirs = {
    enable = true;
    setSessionVariables = true;
  };

  home.homeDirectory = "/home/cajun";
  home = {
    stateVersion = "23.05";
  };

  fonts.fontconfig = {
    enable = true;
  };

  gtk = {
    enable = true;
    gtk4.theme = null; # adopt the new behavior?
    iconTheme = {
      name = "Adwaita-dark";
      package = pkgs.adwaita-icon-theme;
    };

    theme = {
      name = "Adwaita-dark";
      package = pkgs.adwaita-icon-theme;
    };
  };

  systemd.user.timers."wallpaper-tool" = {
    Unit = {
      Description = "Pull new wallpaper from kriegs.net.";
    };

    Timer = {
      OnCalendar = "daily";
      AccuracySec = "1h";
      Persistent = true;
      Unit = "wallpaper-tool.service";
    };

    Install = {
      WantedBy = [ "wallpaper-tool.service" ];
    };
  };

  systemd.user.services."wallpaper-tool" = {
    Unit = {
      Description = "Pull new wallpaper from kriegs.net.";
      After = [
        "network-online.target"
        "hm-graphical-session.target"
      ]; # REVIEW: Does this fix the error about :0 not being found in the journalctl logs?
    };

    Install = {
      WantedBy = [ "timers.target" ];
    };

    Service = {
      Restart = "on-failure";
      RestartSec = "10s";
      ExecStart = "${pkgs.writeShellScript "pull-kriegs-wallpaper" ''
        set -eu
        export DISPLAY=":0"
        ${pkgs.busybox}/bin/sleep 10
        ${pkgs.xhost}/bin/xhost +local:
        ${
          inputs.cajun-wallpaper-tool.packages.${pkgs.stdenv.hostPlatform.system}.default
        }/bin/cajun-kriegs-wallpaper cajun
        ${pkgs.feh}/bin/feh --bg-scale ${home.homeDirectory}/Pictures/wallpaper.jpg
      ''}";
    };
  };

  programs.wezterm = {
    enable = true;
  };
}
