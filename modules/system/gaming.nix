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
    { pkgs, ... }:
    {
      home.packages = [
        pkgs.faugus-launcher
        pkgs.protontricks

        pkgs.neverball
      ];

      # SDL games run on Wayland rather than Xwayland
      home.sessionVariables.SDL_VIDEO_DRIVER = "wayland";

      # cf. https://raw.githubusercontent.com/flightlessmango/MangoHud/master/data/MangoHud.conf
      programs.mangohud = with paletteBareHex; {
        enable = true;
        enableSessionWide = true;
        settings = {
          vsync = 1; # 0 = adaptive; 1 = off; 2 = mailbox; 3 = on
          fps_limit = 160;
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
