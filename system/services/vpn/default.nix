{ ... }:
{
  imports = [
    ./wireguard.nix
    ./wg-quick.nix
    ./openvpn.nix
    # ./globalprotect.nix
  ];
}
