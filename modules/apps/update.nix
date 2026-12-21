{ config, ... }:
{
  flake.modules.homeManager.apps.imports = [ config.flake.modules.homeManager.update ];

  flake.modules.homeManager.update =
    { config, pkgs, ... }:
    {
      home.sessionVariables.NH_FLAKE = "${config.home.homeDirectory}/aenix";

      home.packages = [
        (pkgs.writeShellApplication {
          name = "update";
          text =
            if pkgs.stdenv.hostPlatform.isDarwin then
              # The switch also upgrades the Homebrew apps.
              "nh darwin switch --update"
            else
              ''
                nh os switch --update
                fwupdmgr refresh --force
                # get-updates fails when there is nothing to install.
                if fwupdmgr get-updates; then fwupdmgr update; fi
              '';
        })
      ];
    };
}
