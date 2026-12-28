{ ... }:
{
  imports = [
    # Audio & Music
    ./spotify/default.nix
    # WM Setup
    ./powertop/default.nix
    # Virtualization
    ./virtualization/virtualization.nix
    # Social
    ./social/default.nix
  ];
}
