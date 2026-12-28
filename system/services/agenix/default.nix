{
  inputs,
  config,
  pkgs,
  ...
}:
{
  # imports = [ <agenix/modules/age.nix> ];
  imports = [ inputs.agenix.nixosModules.default ];
  # environment.systemPackages = [ (pkgs.callPackage <agenix/pkgs/agenix.nix> {}) ];
  environment.systemPackages = [ inputs.agenix.packages.x86_64-linux.default ];

  age.secrets.nuwave = {
    file = ./secrets/NUwave.age;
    owner = "cajun";
  };

  age.identityPaths = [ "/home/cajun/.ssh/id_ed25519" ];
}
