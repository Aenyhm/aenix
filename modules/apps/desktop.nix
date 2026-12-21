let
  # Desktop apps of both systems, listed once: the nixpkgs package on Linux, the Homebrew cask on the Mac.
  # Without a cask, the Mac installs the nixpkgs package too. Without a package, the app is Mac only, or
  # its own module installs it on Linux.
  shared = [
    { cask = "brave-browser"; }
    { cask = "firefox"; }
    # Their own updater is off: Homebrew upgrades them at each switch, as Nix does on Linux.
    {
      cask = {
        name = "ghostty";
        greedy = true;
      };
      macPersonal = true;
    }
    {
      cask = {
        name = "zed";
        greedy = true;
      };
      macPersonal = true;
    }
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
      macPersonal = true;
    }
    {
      nix = "obsidian";
      cask = "obsidian";
      macPersonal = true;
    }
    {
      nix = "spotify";
      cask = "spotify";
      macPersonal = true;
    }
    {
      nix = "vlc";
      cask = "vlc";
    }
  ];
  # The main account's own: aenyhm on Linux, fabien on the Mac. A shared app with macPersonal is the main
  # account's own on the Mac only, whose other account does not use it.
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
    { cask = "steam"; }
    # Its own Syncthing, with the menu bar icon: the tray is Linux only.
    { cask = "syncthing-app"; }
  ];

  nixPackages = pkgs: apps: map (app: pkgs.${app.nix}) (builtins.filter (app: app ? nix) apps);
  casks =
    apps:
    map (app: if builtins.isString app.cask then { name = app.cask; } else app.cask) (
      builtins.filter (app: app ? cask) apps
    );
  withoutCask = builtins.filter (app: !(app ? cask));
  macPersonal = app: app.macPersonal or false;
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
      casks (builtins.filter (app: !macPersonal app) shared)
      ++ map (cask: cask // { args.appdir = "~/Applications"; }) (
        casks (personal ++ builtins.filter macPersonal shared)
      );
    environment.systemPackages = nixPackages pkgs (withoutCask shared);
    home-manager.users.fabien.home.packages = nixPackages pkgs (withoutCask personal);
  };
}
