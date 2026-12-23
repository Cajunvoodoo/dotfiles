{
  config,
  pkgs,
  ...
}:
{
  environment.systemPackages = with pkgs; [
    telegram-desktop
    discord-ptb
    fluxer-bin
  ];
}
