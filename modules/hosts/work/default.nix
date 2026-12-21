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
    # sched-ext scheduler: the desktop stays responsive while tests load every core.
    # --autopower follows the power profile (performance on AC, powersave on battery)
    services.scx-loader = {
      enable = true;
      config = {
        default_sched = "scx_lavd";
        scheds.scx_lavd.auto_mode = [ "--autopower" ];
      };
    };
    # The release that created this host's data: never change it.
    system.stateVersion = "26.05";
  };

  flake.nixosConfigurations.fnouaillat-work = inputs.nixpkgs.lib.nixosSystem {
    specialArgs = { inherit inputs; };
    modules = [ nixos.host-work ];
  };
}
