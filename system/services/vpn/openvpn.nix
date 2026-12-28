{ config, ... }:
{
  # OpenVPN connections from a provider's .ovpn file.
  services.openvpn.servers = {
    # Plaintext: the .ovpn sits next to this file and is committed with it.
    # Only for configs whose keys can be public later (e.g. competitions).
    # example = {
    #   config = ''config ${./example.ovpn} '';
    #   autoStart = false; # start with: sudo systemctl start openvpn-example
    # };

    # Encrypted: the .ovpn is an agenix secret (see ./README.md).
    # example = {
    #   config = "config ${config.age.secrets.example-ovpn.path}";
    #   autoStart = false; # start with: sudo systemctl start openvpn-example
    # };
  };

  # Open the port and protocol from the .ovpn's `remote` line
  # (e.g. `remote vpn.example.com 1194 udp`).
  # networking.firewall.allowedUDPPorts = [ 1194 ];
  # networking.firewall.allowedTCPPorts = [ 443 ];
}
