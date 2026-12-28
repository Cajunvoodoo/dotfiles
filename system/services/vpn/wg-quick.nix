{ config, ... }:
{
  # WireGuard tunnels from a provider's .conf file.
  # See ./README.md for adding the .conf as an agenix secret first.
  networking.wg-quick.interfaces = {
    # example = {
    #   configFile = config.age.secrets.example-wg.path;
    #   autostart = false; # start with: sudo systemctl start wg-quick-example
    # };
  };
}
