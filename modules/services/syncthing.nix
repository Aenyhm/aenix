{ config, ... }:
let
  hm = config.flake.modules.homeManager;
in
{
  flake.modules.nixos.syncthing = {
    networking.firewall = {
      allowedTCPPorts = [ 22000 ];
      allowedUDPPorts = [
        22000
        21027
      ];
    };
    home-manager.sharedModules = [ hm.syncthing ];
  };

  flake.modules.homeManager.syncthing = { pkgs, ... }: {
    services.syncthing = {
      enable = true;
      # Devices and folders are set in the GUI, a rebuild keeps them
      overrideDevices = false;
      overrideFolders = false;
      tray = {
        enable = true;
        # The full Qt app, needed while configuring it. From unstable: the 26.11 build fails its tests
        # TODO: back to pkgs.syncthingtray once the 26.11 one is in the binary cache
        package = pkgs.unstable.syncthingtray;
      };
    };
  };
}
