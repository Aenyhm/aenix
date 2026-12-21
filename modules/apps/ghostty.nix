{
  config,
  monoFont,
  palette,
  ...
}:
{
  flake.modules.homeManager.apps.imports = [ config.flake.modules.homeManager.ghostty ];

  flake.modules.homeManager.ghostty = { lib, pkgs, ... }: {
    programs.ghostty = {
      enable = true;
      # On macOS the app comes from Homebrew: Nix only writes its config.
      package = lib.mkIf pkgs.stdenv.hostPlatform.isDarwin null;

      # ANSI black is the theme's dark end and white its light end; the bright ones keep the colours.
      themes.aetheme = with palette; {
        inherit background foreground;
        cursor-color = yellow;
        selection-background = selection;
        palette = [
          "0=${selection}"
          "1=${red}"
          "2=${green}"
          "3=${yellow}"
          "4=${blue}"
          "5=${purple}"
          "6=${cyan}"
          "7=${foreground}"
          "8=${comment}"
          "9=${red}"
          "10=${green}"
          "11=${yellow}"
          "12=${blue}"
          "13=${purple}"
          "14=${cyan}"
          "15=${foreground}"
        ];
      };

      settings = {
        theme = "aetheme";
        font-family = monoFont.family;
        # Ghostty picks a weight by its style name.
        font-style = { "100" = "Thin"; }.${toString monoFont.weight};
        font-size = monoFont.pt pkgs;
        window-width = 110;
        window-height = 55;
        keybind = [ "ctrl+t=new_tab" ];
        auto-update = "off"; # macOS only: Homebrew upgrades it at each switch.
      };
    };
  };
}
