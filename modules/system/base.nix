{
  flake.modules.nixos.base =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    {
      options.aenix.users = lib.mkOption {
        type = lib.types.attrsOf (
          lib.types.submodule {
            options = {
              fullName = lib.mkOption { type = lib.types.str; };
              email = lib.mkOption { type = lib.types.str; };
              homeModules = lib.mkOption { type = lib.types.listOf lib.types.deferredModule; };
              # .desktop names pinned in the taskbar, in this order
              launchers = lib.mkOption { type = lib.types.listOf lib.types.str; };
            };
          }
        );
      };
      # How a host drives the ProArt monitor, applied at each login by the desktop module.
      options.aenix.monitor = lib.mkOption {
        type = lib.types.nullOr (
          lib.types.submodule {
            options = {
              refreshRate = lib.mkOption { type = lib.types.int; };
              vrr = lib.mkOption {
                type = lib.types.enum [
                  "never"
                  "always"
                  "automatic"
                ];
              };
            };
          }
        );
        default = null;
      };

      config = {
        users.users = lib.mapAttrs (_: user: {
          isNormalUser = true;
          description = lib.mkDefault user.fullName;
          extraGroups = [
            "networkmanager"
            "wheel"
          ];
        }) config.aenix.users;

        time.timeZone = "Europe/Paris";
        i18n.defaultLocale = "fr_FR.UTF-8";
        services.xserver.xkb = {
          layout = "fr";
          variant = "oss"; # Adds œ, « » and the typographic characters on AltGr.
        };
        console.keyMap = "fr";

        nixpkgs.config.allowUnfree = true;

        fonts.packages = [ pkgs.noto-fonts-color-emoji ];

        networking.networkmanager.enable = true;

        services.avahi = {
          enable = true;
          nssmdns4 = true;
          openFirewall = true;
        };
        services.printing.enable = true;

        # Text to speech for screen readers and web pages, on with every graphical desktop. Orca turns it
        # back on, so it stays off in kde.nix.
        services.speechd.enable = false;

        security.rtkit.enable = true;
        services.pipewire = {
          enable = true;
          alsa.enable = true;
          pulse.enable = true;
        };

        hardware.bluetooth = {
          enable = true;
          settings.General.Experimental = true;
        };

        programs.ssh.startAgent = true;

        services.fwupd.enable = true;

        # Kills the app that thrashes instead of freezing the desktop. By default oomd watches no app,
        # and the kernel waits for the whole swap to fill.
        systemd.oomd.enableUserSlices = true;

        # Binaries built for other distributions, such as uv's Pythons or native wheels, expect the loader
        # and libraries at fixed paths. nix-ld serves them there, with the AppImage library set.
        programs.nix-ld = {
          enable = true;
          libraries = with pkgs.appimageTools.defaultFhsEnvArgs; targetPkgs pkgs ++ multiPkgs pkgs;
        };
        # Scripts starting with #!/bin/bash or calling /usr/bin/<tool> find the tool through the PATH.
        services.envfs.enable = true;

        # Electron apps run natively on Wayland, sharp under fractional scaling.
        environment.sessionVariables.NIXOS_OZONE_WL = "1";
      };
    };
}
