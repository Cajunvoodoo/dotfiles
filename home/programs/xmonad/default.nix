{
  pkgs,
  config,
  inputs,
  stdenv,
  ...
}:
let
  extra = ''
    set +x
    ${pkgs.util-linux}/bin/setterm -blank 0 -powersave off -powerdown 0
    ${pkgs.xset}/bin/xset s off
    ${pkgs.autorandr}/bin/autorandr --change
  '';
  polybarOpts = ''
    ${pkgs.feh}/bin/feh --bg-scale ${config.xdg.userDirs.pictures}/wallpaper.jpg &
    ${pkgs.blueman}/bin/blueman-applet &
    ${pkgs.networkmanagerapplet}/bin/nm-applet --sm-disable --indicator &
  '';
  #TODO: add xcape to the above
in
{
  home.packages = with pkgs; [
    dialog # Dialog boxes on the terminal (to show key bindings)
    networkmanager_dmenu # networkmanager on dmenu
    xcape # keymaps modifier
    xkbcomp # keymaps modifier
    xmodmap # keymaps modifier
    xrandr # display manager (X Resize and Rotate protocol)
    xmobar
    kitty
    dmenu
    playerctl
    inputs.xmobar-cajun.packages.${pkgs.stdenv.hostPlatform.system}.default
    hack-font
    hackgen-nf-font
    hackgen-font
  ];

  programs.kitty.settings = {
    font_family = "Berkeley Mono";
    bold_font = "Berkeley Mono Bold";
    bold_italic_font = "Berkeley Mono Bold Italic";
    italic_font = "Berkeley Mono Italic";
  };

  xresources.properties = {
    #"Xft.dpi" = 180;
    "Xft.autohint" = 0;
    "Xft.hintstyle" = "hintfull";
    "Xft.hinting" = 1;
    "Xft.antialias" = 1;
    #"Xft.rgba" = "rgb";
    "Xcursor*theme" = "Vanilla-DMZ-AA";
    #"Xcursor*size" = 24;
  };

  xsession = {
    enable = true;

    numlock.enable = true;

    initExtra = extra + polybarOpts;

    windowManager.xmonad = {
      enable = true;
      enableContribAndExtras = true;
      extraPackages =
        hp: with hp; [
          megaparsec
        ];
      libFiles = {
        "Autostart.hs" = ./lib/Autostart.hs;
      };
      config = ./xmonad.hs;
    };
  };
  xdg.configFile."xmonad/autostart".text = ''
    1: {class="Emacs", spawnTimeout=10} ec
    2: {class="firefox", spawnTimeout=10} firefox
    3: {class="discord-ptb", spawnTimeout=20} discord-ptb
  '';

}
