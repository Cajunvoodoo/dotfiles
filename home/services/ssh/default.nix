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

    matchBlocks = {
      "cajun-desktop" = {
        user = "Thomas";
        controlMaster = "auto";
        controlPath = "~/.ssh/cm-%r@%h:%p";
        controlPersist = "20m";
      };
      "debian" = {
        user = "cajun";
        proxyJump = "cajun-desktop";
        controlMaster = "auto";
        controlPath = "~/.ssh/cm-%r@%h:%p";
        controlPersist = "20m";
      };
    };
    #package = pkgs.libsForQt5.ksshaskpass;
  };
}
