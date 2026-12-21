let
  # Desktop apps of both systems, listed once: the nixpkgs package on Linux, the Homebrew cask on the
  # Mac. Without a cask, the Mac installs the nixpkgs package too. Apps with their own module are not here
  shared = [
    {
      nix = "gimp";
      cask = "gimp";
    }
    {
      nix = "libreoffice-qt";
      cask = "libreoffice";
    }
    {
      nix = "meld";
      cask = "meld";
    }
    {
      nix = "obsidian";
      cask = "obsidian";
    }
    {
      nix = "spotify";
      cask = "spotify";
    }
    {
      nix = "vlc";
      cask = "vlc";
    }
  ];
  # The main account's own: aenyhm on Linux, fabien on the Mac
  personal = [
    {
      nix = "element-desktop";
      cask = "element";
    }
    {
      nix = "signal-desktop";
      cask = "signal";
    }
    { nix = "tenacity"; }
  ];

  nixPackages = pkgs: map (app: pkgs.${app.nix});
  casks = apps: map (app: app.cask) (builtins.filter (app: app ? cask) apps);
  withoutCask = builtins.filter (app: !(app ? cask));
in
{
  flake.modules.homeManager.apps = { pkgs, ... }: {
    home.packages = nixPackages pkgs shared;
  };
  flake.modules.homeManager.aenyhm = { pkgs, ... }: {
    home.packages = nixPackages pkgs personal;
  };

  flake.modules.darwin.host-mac = { pkgs, ... }: {
    # Shared ones in /Applications for both accounts, personal ones in the main account's ~/Applications
    homebrew.casks =
      casks shared
      ++ map (name: {
        inherit name;
        args.appdir = "~/Applications";
      }) (casks personal);
    environment.systemPackages = nixPackages pkgs (withoutCask shared);
    home-manager.users.fabien.home.packages = nixPackages pkgs (withoutCask personal);
  };
}
