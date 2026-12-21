{ pkgs, ... }:
{
  programs.ssh = {
    enable = true;
    enableDefaultConfig = false;
    extraConfig = ''
      IdentityFile ~/.ssh/hacker96
      IdentityFile ~/.ssh/desktop_ed25519
      IdentityFile ~/.ssh/id_ed25519
      IdentityFile ~/.ssh/desktop_ed25519
      IdentityFile ~/.ssh/id_rsa_remarkable
    '';

    settings."*" = {
      ForwardAgent = false;
      AddKeysToAgent = "no";
      Compression = false;
      ServerAliveInterval = 0;
      ServerAliveCountMax = 3;
      HashKnownHosts = false;
      UserKnownHostsFile = "~/.ssh/known_hosts";
      ControlMaster = "no";
      ControlPath = "~/.ssh/master-%r@%n:%p";
      ControlPersist = "no";
    };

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
  };
}
