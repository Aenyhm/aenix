{ config, inputs, ... }:
let
  hm = config.flake.modules.homeManager;
  settings = {
    useGlobalPkgs = true;
    useUserPackages = true;
    # A file in the way of a managed one is renamed instead of failing the switch.
    backupFileExtension = "backup";
  };
in
{
  flake.modules.darwin.host-mac = {
    imports = [ inputs.home-manager.darwinModules.home-manager ];
    home-manager = settings;
  };

  flake.modules.nixos.home-manager =
    {
      config,
      inputs,
      lib,
      ...
    }:
    {
      imports = [ inputs.home-manager.nixosModules.home-manager ];
      home-manager = settings // {
        extraSpecialArgs = { inherit inputs; };
        users = lib.mapAttrs (_: user: {
          imports = [ hm.base ] ++ user.homeModules;
          programs.git.settings.user = {
            name = user.fullName;
            inherit (user) email;
          };
        }) config.aenix.users;
      };
    };

  # home.username and home.homeDirectory come from the NixOS user.
  flake.modules.homeManager.base = { osConfig, ... }: {
    home.stateVersion = osConfig.system.stateVersion;
  };
}
