{ config, ... }:
let
  hm = config.flake.modules.homeManager;
in
{
  flake.modules.nixos.syncthing = {
    # A home-manager service cannot open the firewall. 22000 syncs, 21027 finds the local devices.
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
      # Devices and folders are set in the GUI: a rebuild keeps them.
      overrideDevices = false;
      overrideFolders = false;
      tray = {
        enable = true;
        package = pkgs.syncthingtray; # The default, syncthingtray-minimal, has no settings window.
      };
    };
  };
}
