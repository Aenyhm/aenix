{
  config,
  inputs,
  private,
  ...
}:
let
  inherit (config.flake.modules) nixos;
in
{
  flake.modules.nixos.host-home = { ... }: {
    imports = with nixos; [
      home-hardware
      boot
      base
      nix
      home-manager
      kde
      syncthing
      docker
      gaming
      nas-music
      aenyhm
      fnouaillat
    ];

    networking.hostName = "aenyhm-home-linux";
    # The release that created this host's data: never change it.
    system.stateVersion = "26.05";

    hardware.graphics.enable = true;
    services.xserver.videoDrivers = [ "nvidia" ];
    hardware.nvidia = {
      open = true; # The open kernel module, for Turing (RTX 20) and newer GPUs
      # Saves the video memory across suspend: without it, the session can come back corrupted.
      powerManagement.enable = true;
    };
    # Motherboard fan and pump sensors (NCT6798), not loaded automatically
    boot.kernelModules = [ "nct6775" ];
    # No flags: the loader would add --autopilot.
    services.scx-loader.config.scheds.scx_lavd.auto_mode = [ ];
    aenix.monitor = {
      refreshRate = 160;
      # "automatic" turns it off at each alt-tab out of a game, and the monitor takes seconds to resync.
      vrr = "always";
    };
    time.hardwareClockInLocalTime = true; # Windows keeps the RTC in local time.
    boot.loader.grub.useOSProber = true;

    # Backup work session, without the company agents, which would monitor the whole machine.
    # Sets only the login screen name: git reads aenix.users.
    users.users.fnouaillat.description = private.workName;

    # Both sessions can run at once, so this Syncthing needs other ports.
    home-manager.users.fnouaillat.services.syncthing = {
      guiAddress = "127.0.0.1:8385";
      settings.options.listenAddresses = [
        "tcp://:22001"
        "quic://:22001"
        # Listing addresses replaces "default", which included the relays.
        "dynamic+https://relays.syncthing.net/endpoint"
      ];
    };
    networking.firewall = {
      allowedTCPPorts = [ 22001 ];
      allowedUDPPorts = [ 22001 ];
    };
    # Lets the file manager open a USB iPhone once it trusts this computer.
    services.usbmuxd.enable = true;
  };

  flake.nixosConfigurations.aenyhm-home-linux = inputs.nixpkgs.lib.nixosSystem {
    specialArgs = { inherit inputs; };
    modules = [ nixos.host-home ];
  };
}
