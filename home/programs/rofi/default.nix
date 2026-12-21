{ pkgs, ... }:
{
  programs.rofi = {
    enable = false;
    terminal = "${pkgs.wezterm}/bin/wezterm";
    theme = ./theme.rafi;
  };
}
