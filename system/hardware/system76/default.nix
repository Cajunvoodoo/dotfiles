{ pkgs, ... }:
{
  hardware.system76 = {
    enableAll = true;
    power-daemon.enable = false;
  };
}
