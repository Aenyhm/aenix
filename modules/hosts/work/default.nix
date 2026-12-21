{ config, inputs, ... }:
let
  inherit (config.flake.modules) nixos;
in
{
  flake.modules.nixos.host-work = {
    imports = with nixos; [
      work-hardware
      boot
      base
      nix
      home-manager
      kde
      syncthing
      docker
      company
      nas-music
      fnouaillat
    ];
    networking.hostName = "fnouaillat-work";
    # Follows the power profile: performance on AC, powersave on battery.
    services.scx-loader.config.scheds.scx_lavd.auto_mode = [ "--autopower" ];
    # No games here: 120 Hz rather than 160 spares the laptop's GPU, and VRR stays off.
    aenix.monitor = {
      refreshRate = 120;
      vrr = "never";
    };
    # The release that created this host's data: never change it.
    system.stateVersion = "26.05";
  };

  flake.nixosConfigurations.fnouaillat-work = inputs.nixpkgs.lib.nixosSystem {
    specialArgs = { inherit inputs; };
    modules = [ nixos.host-work ];
  };
}
