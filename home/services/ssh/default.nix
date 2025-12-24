{ pkgs, ... }:
{
  programs.ssh = {
    enable = true;
    extraConfig = ''
      IdentityFile ~/.ssh/hacker96
      IdentityFile ~/.ssh/desktop_ed25519
      IdentityFile ~/.ssh/id_ed25519
      IdentityFile ~/.ssh/desktop_ed25519
      IdentityFile ~/.ssh/id_rsa_remarkable
    '';
    #package = pkgs.libsForQt5.ksshaskpass;
  };
}
