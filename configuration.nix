# Edit this configuration file to define what should be installed on
# your system.  Help is available in the configuration.nix(5) man page
# and in the NixOS manual (accessible by running ‘nixos-help’).
{
  inputs,
  variables,
  config,
  pkgs,
  lib,
  ...
}:
{
  imports = [
    #include system configuration, which does not rely on home-manager
    ./system/system.nix
  ];

  nix = {
    package = pkgs.lixPackageSets.stable.lix;
    optimise = {
      automatic = true;
      dates = [ "01:00" ];
    };
    settings = {
      auto-optimise-store = true;
      experimental-features = [
        "nix-command"
        "flakes"
      ];
      trusted-users = [ "@wheel" ];
      substituters = [
        "https://cache.nixos.org/"
        "https://nix-community.cachix.org"
        "https://pre-commit-hooks.cachix.org"
        "https://pwndbg.cachix.org"
      ];
      trusted-public-keys = [
        "cache.nixos.org-1:6NCHdD59X431o0gWypbMrAURkbJ16ZPMQFGspcDShjY="
        "haskell:WskuxROW5pPy83rt3ZXnff09gvnu80yovdeKDw5Gi3o="
        "nix-community.cachix.org-1:mB9FSh9qf2dCimDSUo8Zy7bkq5CX+/rkCWyvRCYg3Fs="
        "pre-commit-hooks.cachix.org-1:Pkk3Panw5AW24TOv6kz3PvLhlH8puAsJTBbOPmBo7Rc="
        "pwndbg.cachix.org-1:HhtIpP7j73SnuzLgobqqa8LVTng5Qi36sQtNt79cD3k="
      ];
    };
    nixPath = [
      "nixpkgs=${inputs.nixpkgs}" # FLAKE, NIXD
      #FIXME: make this dependent on a variable instead of strictly cajun
      "/nix/var/nix/profiles/per-user/root/channels"
    ];
  };

  documentation = {
    enable = true;
    dev.enable = true;
    nixos.enable = true;
    man = {
      enable = true;
      cache.enable = false; # SLOW
    };
  };

  # Use the latest kernel version.
  boot = {
    kernelPackages = pkgs.linuxPackages_latest;
    extraModulePackages = with config.boot.kernelPackages; [ xpadneo ];
    extraModprobeConfig = ''
      options bluetooth disable_ertm=Y
    '';
  };
  # Support bluetooth xbox controller.
  hardware.xpadneo.enable = true;
  hardware.steam-hardware.enable = true;

  # Enables NixOS to compile and run software for these systems using
  # qemu emulation.
  # TODO: add packages that are useful (e.g. the dynamic loaders, other such things)
  #       to the binfmt dependencies
  boot.binfmt.emulatedSystems = [
    "aarch64-linux"
    "x86_64-windows"
    "riscv64-linux"
    "i686-linux"
  ];

  # Bootloader.
  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;

  # Setup keyfile
  boot.initrd.secrets = {
    "/crypto_keyfile.bin" = null;
  };

  # Enable swap on luks
  boot.initrd.luks.devices."luks-d89b562b-2f43-4f4e-b811-f712bec9c992".device =
    "/dev/disk/by-uuid/d89b562b-2f43-4f4e-b811-f712bec9c992";
  boot.initrd.luks.devices."luks-d89b562b-2f43-4f4e-b811-f712bec9c992".keyFile =
    "/crypto_keyfile.bin";

  # required for MagicDNS to work
  services.resolved.enable = true;
  systemd.network.wait-online.enable = false;
  systemd.services.NetworkManager-wait-online.enable = lib.mkForce false;
  services.tailscale = {
    enable = true; # Currently disabled to save battery life (too many wakeups per second)
    openFirewall = true;
    useRoutingFeatures = "both";
  };

  services.openssh = {
    enable = true;
    settings = {
      PasswordAuthentication = false;
      AllowUsers = [ "cajun" ];
    };
  };

  # Set your time zone.
  time.timeZone = null;
  services.automatic-timezoned.enable = true;

  # Select internationalisation properties.
  i18n.defaultLocale = "en_US.UTF-8";

  i18n.extraLocaleSettings = {
    LC_ADDRESS = "en_US.UTF-8";
    LC_IDENTIFICATION = "en_US.UTF-8";
    LC_MEASUREMENT = "en_US.UTF-8";
    LC_MONETARY = "en_US.UTF-8";
    LC_NAME = "en_US.UTF-8";
    LC_NUMERIC = "en_US.UTF-8";
    LC_PAPER = "en_US.UTF-8";
    LC_TELEPHONE = "en_US.UTF-8";
    LC_TIME = "en_US.UTF-8";
  };

  programs.dconf.enable = true;
  programs.fish.enable = true;
  environment.shells = [
    pkgs.bashInteractive
    pkgs.fish
  ];

  # Enable CUPS to print documents.
  services.printing.enable = false;

  services.avahi = {
    enable = true;
    nssmdns4 = true;
    openFirewall = true;
  };

  # Enable sound with pipewire.
  services.pulseaudio.enable = false;
  security.rtkit.enable = true;
  services.pipewire = {
    enable = true;
    alsa.enable = true;
    alsa.support32Bit = true;
    pulse.enable = true;
  };

  # Define a user account. Don't forget to set a password with ‘passwd’.
  users.users.cajun = {
    isNormalUser = true;
    description = "cajun";
    extraGroups = [
      "networkmanager"
      "wheel"
      "video"
      "xrdp"
    ];
    shell = pkgs.fish;

    openssh.authorizedKeys.keys = [
      "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAINmvR3ySxKdlez065jxyzz1eCK5BOuljTJaiAB7rVz9f windows desktop"
    ];
    packages = with pkgs; [
      firefox
      fish
      niv
      nixd # A better nix language server
      slack
      obs-studio
      zoom-us

      nix-output-monitor
      binutils
      net-tools
      bintools
      file

      units

      sshfs

      steam-run

      minigalaxy
      lutris # GoG Games

      moor # better pager (previously moar)
      procs # better ps

      pavucontrol # Audio control (I hate linux)
      alsa-utils

      inetutils # Why isn't this installed by default??
      p7zip

      signal-desktop # Always out of date :3

      remmina # RDP

      arandr # you know why
      htop
      ncdu

      tailscale
      openvpn

      pijul

      obsidian

      openssl
      networkmanagerapplet
      magic-wormhole-rs
      ferium
      prismlauncher
      deadlock-mod-manager

      libreoffice
      vlc
      ffmpeg

      neovim
    ];
  };

  services.mullvad-vpn = {
    enable = true;
    gui.enable = true;
  };

  # Dynamic loader assistance for pre-build binaries
  programs.nix-ld = {
    enable = true;
    libraries = with pkgs; [
      # Without these it silently fails
      libXinerama
      libXcursor
      libXrender
      libXScrnSaver
      libXi
      libSM
      libICE

      libXt
      libXmu
      libXft
    ];
  };

  programs.steam = {
    enable = true;
    remotePlay.openFirewall = true; # Open ports in the firewall for Steam Remote Play
    dedicatedServer.openFirewall = true; # Open ports in the firewall for Source Dedicated Server
  };

  environment.sessionVariables = {
    NIXD_FLAGS = "--inlay-hints=true --semantic-tokens=true";
  };

  # List packages installed in system profile. To search, run:
  # $ nix search wget
  environment.systemPackages = with pkgs; [
    vim # Do not forget to add an editor to edit configuration.nix! The Nano editor is also installed by default.
    dmenu
    # SOLUTION: write a function that just runs it normally, rather than making
    # a new default.nix and whatnot
    (callPackage ./rcu { })

    (callPackage ./binaryninja.nix { python = python3; })
    (callPackage ./ida.nix { })

    steam-run
    freetype
    wireshark
    spice-gtk
    # server management
    terraform
    flyctl
    # linux manpages
    linux-manual
    man-pages
    man-pages-posix

    icu # requirement for dotnet & rider
    fontconfig
    virtiofsd
    wireguard-ui
    wireguard-tools

    # Games
    vintagestory
    beyond-all-reason
  ];

  # This value determines the NixOS release from which the default
  # settings for stateful data, like file locations and database versions
  # on your system were taken. It‘s perfectly fine and recommended to leave
  # this value at the release version of the first install of this system.
  # Before changing this value read the documentation for this option
  # (e.g. man configuration.nix or on https://nixos.org/nixos/options.html).
  system.stateVersion = "23.05"; # Did you read the comment?
}
