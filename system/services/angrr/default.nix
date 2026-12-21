{ config, pkgs, ... }:

{
  services.angrr = {
    enable = true;
    period = "7d";
  };

  nix.gc.automatic = true;
}
