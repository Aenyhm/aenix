{
  config,
  defaultBrowser,
  monoFont,
  ...
}:
let
  hm = config.flake.modules.homeManager;
in
{
  flake.modules.nixos.kde = { pkgs, ... }: {
    services.displayManager.sddm = {
      enable = true;
      wayland.enable = true;
      settings.General.RememberLastSession = true;
    };

    services.desktopManager.plasma6.enable = true;
    environment.plasma6.excludePackages = with pkgs.kdePackages; [
      discover
      elisa
      kate
      konsole
    ];

    # KMail, Kontact and Merkuro's contacts widget in the tray
    programs.kde-pim.enable = false;
    # Screen reader: it turns speech-dispatcher back on, which base.nix turns off.
    services.orca.enable = false;

    environment.systemPackages = with pkgs.kdePackages; [
      arianna
      kamoso
      kcalc
      kcolorchooser
      partitionmanager
      sddm-kcm # The login screen page of the settings
      skanlite
    ];
    # Added to the default applications of apps/common.nix
    xdg.mime.defaultApplications = {
      "inode/directory" = "org.kde.dolphin.desktop";
      "application/pdf" = "org.kde.okular.desktop";
      "image/png" = "org.kde.gwenview.desktop";
      "image/jpeg" = "org.kde.gwenview.desktop";
    };
    home-manager.sharedModules = [ hm.kde ];
  };

  # Only the keys below are written: anything else stays editable from the KDE settings.
  flake.modules.homeManager.kde =
    {
      config,
      inputs,
      lib,
      osConfig,
      pkgs,
      ...
    }:
    let
      # No colour set: Plasma picks one per sensor.
      monitor = title: sensor: {
        systemMonitor = {
          inherit title;
          displayStyle = "org.kde.ksysguard.piechart";
          totalSensors = [ sensor ];
          settings.Sensors.highPrioritySensorIds = ''["${sensor}"]'';
          settings.Appearance.updateRateLimit = 3000; # In ms: the default 500 draws the eye.
        };
      };
      # Where KDE keeps the wallpaper, and where it is saved across a panel rebuild
      applets = "${config.xdg.configHome}/plasma-org.kde.plasma.desktop-appletsrc";
      saved = "${config.xdg.dataHome}/plasma-manager/wallpaper";
      # Dolphin goes right after the terminal, the first launcher of every user.
      launchers = osConfig.aenix.users.${config.home.username}.launchers;
    in
    {
      imports = [ inputs.plasma-manager.homeModules.plasma-manager ];

      # Plasma Integration: media controls and downloads of the browsers in the Plasma tray
      programs.firefox = {
        nativeMessagingHosts = [ pkgs.kdePackages.plasma-browser-integration ];
        policies.ExtensionSettings."plasma-browser-integration@kde.org" = {
          installation_mode = "normal_installed";
          install_url = "https://addons.mozilla.org/firefox/downloads/latest/plasma-integration/latest.xpi";
          private_browsing = true;
        };
      };
      programs.brave.extensions = [ { id = "cimiefiiaegbelhefglklhhakcgmhkai"; } ];

      programs.plasma = {
        enable = true;
        # KDE keeps the display settings in a file it rewrites, which plasma-manager does not manage.
        startup.startupScript.monitor = lib.mkIf (osConfig.aenix.monitor != null) {
          runAlways = true;
          text = with osConfig.aenix.monitor; ''
            # KWin names an output after its connector, which changes with the host and the port.
            edid=$(grep -al PA27UCGE /sys/class/drm/*/edid | head -1)
            [ -n "$edid" ] || exit 0
            connector=$(basename "$(dirname "$edid")")
            o=output.''${connector#card*-}
            # HDR off: its presets run the backlight at 300 nits or more, against 200 in SDR, so more heat.
            # Built-in colour profile: KDE maps the apps' sRGB colours to the panel's wider gamut, from the EDID.
            # Efficiency: preferring accuracy broke the display of an Intel laptop.
            ${pkgs.kdePackages.libkscreen}/bin/kscreen-doctor $o.mode.3840x2160@${toString refreshRate} \
              $o.vrrpolicy.${vrr} $o.hdr.disable $o.colorProfileSource.EDID $o.colorPowerTradeoff.preferEfficiency
          '';
        };
        # When the panel changes, plasma-manager's panel script (priority 2) rewrites the file that holds
        # the wallpaper, and loses it. These save it before that script and restore it after.
        # runAlways runs them at every login, not only when their text changes.
        startup.startupScript.wallpaper_save = {
          priority = 1;
          runAlways = true;
          text = ''
            image=$(grep -m1 '^Image=' ${applets} 2>/dev/null | cut -d= -f2- | sed 's|^file://||')
            if [ -n "$image" ]; then echo "$image" > ${saved}; fi
          '';
        };
        startup.startupScript.wallpaper_restore = {
          priority = 4;
          runAlways = true;
          text = ''
            image=$(cat ${saved} 2>/dev/null)
            if [ -n "$image" ] && ! grep -qF "$image" ${applets} 2>/dev/null; then
              plasma-apply-wallpaperimage "$image"
            fi
          '';
        };
        input.keyboard.numlockOnStartup = "on";
        # Applied once: a theme picked in the system settings then stays.
        workspace = {
          colorScheme = "BreezeDark";
          theme = "breeze-dark";
        };
        fonts.fixedWidth = {
          inherit (monoFont) family weight;
          pointSize = 10;
        };

        kwin.virtualDesktops.number = 1;

        # Only the AC section applies to a desktop without battery.
        powerdevil = {
          AC.powerProfile = "performance";
          battery.powerProfile = "powerSaving";
          lowBattery.powerProfile = "powerSaving";
        };
        # 15 minutes is the most a company security policy tolerates.
        kscreenlocker = {
          timeout = 15; # Minutes
          passwordRequiredDelay = 60; # Seconds
        };

        panels = [
          {
            location = "right";
            height = 44;
            floating = false;
            widgets = [
              "org.kde.plasma.kickoff"
              {
                iconTasks = {
                  launchers = map (app: "applications:${app}.desktop") (
                    lib.take 1 launchers ++ [ "org.kde.dolphin" ] ++ lib.drop 1 launchers
                  );
                  appearance.iconSpacing = "small";
                };
              }
              (monitor "CPU" "cpu/all/usage")
              (monitor "RAM" "memory/physical/usedPercent")
              (monitor "Swap" "memory/swap/usedPercent")
              "org.kde.plasma.systemtray"
              {
                digitalClock.date = {
                  format.custom = "ddd d/M";
                  position = "belowTime";
                };
              }
              "org.kde.plasma.showdesktop"
            ];
          }
        ];

        configFile = {
          kdeglobals.KDE.AnimationDurationFactor = 0; # Instant
          kdeglobals.General = {
            BrowserApplication = "${defaultBrowser}.desktop";
            TerminalApplication = "ghostty";
            TerminalService = "com.mitchellh.ghostty.desktop";
          };
          kdeglobals."KFileDialog Settings" = {
            "Allow Expansion" = false;
            "Show hidden files" = true;
          };
          kded6rc.Module-donationmessage.autoload = false;
          kwinrc.NightColor.Active = true;
          kwinrc.Plugins.shakecursorEnabled = false;
          kservicemenurc.Show.hidefileitemaction = false;
          dolphinrc = {
            DetailsMode.ExpandableFolders = false;
            DetailsMode.PreviewSize = 32;
            General.OpenExternallyCalledFolderInNewTab = true;
            General.ShowFullPathInTitlebar = true;
            MainWindow.MenuBar = "Disabled";
            "Notification Messages".ConfirmRenameFileType = false;
          };
        };
      };
    };
}
