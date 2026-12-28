{ pkgs, ... }: {
  environment.systemPackages = with pkgs; [
    openconnect
    globalprotect-openconnect
  ];

  services.globalprotect = {
    enable = true;
    settings = {
      "vpn.northeastern.edu" = {
        openconnect-args = "--user=dwyer.t";
      };
    };
  };
}
