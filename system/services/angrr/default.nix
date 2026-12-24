{ config, pkgs, ... }:

{
  services.angrr = {
    enable = true;
    # period = "7d";
    settings = {
      temporary-root-policies = {
        direnv = {
          path-regex = "/\\.direnv/";
          period = "14d";
        };
        result = {
          path-regex = "/result[^/]*$";
          period = "3d";
        };
        # You can define your own policies
        # ...
      };
      profile-policies = {
        system = {
          profile-paths = [ "/nix/var/nix/profiles/system" ];
          keep-since = "14d";
          keep-latest-n = 5;
          keep-booted-system = true;
          keep-current-system = true;
          # Since 0.2.4
          # "Grandfather-father-son" rotation scheme
          # See `man 5 angrr`
          keep-n-per-bucket = [
            {
              bucket-window = "1 day";
              bucket-amount = 7;
            }
            {
              bucket-window = "1 week";
              bucket-amount = 4;
            }
          ];
        };
        user = {
          enable = true;
          profile-paths = [
            "~/.local/state/nix/profiles/profile"
            "/nix/var/nix/profiles/per-user/root/profile"
          ];
          keep-since = "1d";
          keep-latest-n = 1;
        };
      };
    };
  };

  # TODO: add store roots to the files I've added manually.
  nix.gc.automatic = true;
}
