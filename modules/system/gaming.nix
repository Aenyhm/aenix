{ paletteBareHex, ... }:
{
  flake.modules.nixos.gaming = { pkgs, ... }: {
    # Steam also enables 32-bit graphics and audio.
    programs.steam = {
      enable = true;
      remotePlay.openFirewall = true;
      # From nixpkgs, so it updates with the system rather than through ProtonUp.
      extraCompatPackages = [ pkgs.proton-ge-bin ];
    };
    programs.gamescope.enable = true;
    programs.gamemode.enable = true;
  };

  flake.modules.homeManager.gaming =
    { osConfig, pkgs, ... }:
    {
      home.packages = [
        pkgs.faugus-launcher
        pkgs.protontricks

        pkgs.neverball
      ];

      # cf. https://raw.githubusercontent.com/flightlessmango/MangoHud/master/data/MangoHud.conf
      programs.mangohud = with paletteBareHex; {
        enable = true;
        enableSessionWide = true;
        settings = {
          # 3, vsync on: a frame that runs early waits for the refresh instead of tearing.
          # The NVIDIA driver on Wayland offers only 1 (off) and 3: MangoHud ignores any other value.
          vsync = 3;
          # 3 under the refresh, as Blur Busters advises: VRR then shows each frame as it comes, and vsync never waits.
          fps_limit = osConfig.aenix.monitor.refreshRate - 3;
          frametime = false;
          frame_timing = false;
          gpu_stats = true;
          cpu_stats = true;
          fps = true;
          wine = true; # Shows the Proton version.
          gamemode = true;

          toggle_hud = "Shift_L+F12";
          no_display = true; # MangoHud loads in every Vulkan app: hidden until toggled.
          round_corners = 8;
          background_color = background;
          text_color = foreground;
          gpu_color = blue;
          cpu_color = green;
          engine_color = yellow; # FPS & Gamemode
          wine_color = orange;
        };
      };

      programs.prismlauncher.enable = true; # Minecraft launcher
    };
}
