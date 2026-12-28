{
  config,
  pkgs,
  ...
}:
{
  programs.home-manager.enable = true;

  imports = [
    # Desktop
    ./xmonad/default.nix
    # Shell
    ./fish/default.nix
    # Tools
    ./git/default.nix
    ./direnv/default.nix
    # Editor
    ./doom-emacs/default.nix
    # Audio & Music
    ./audacity/default.nix
    # Screenshot Utility
    ./fireshot/default.nix
    # Misc
    ./feh/default.nix
    ./dependencies/default.nix
  ];
}
