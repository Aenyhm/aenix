{ monoFont, ... }:
let
  # Pango reads a weight by its name only: a number is taken as part of the family.
  weightName = { "100" = "Thin"; }.${toString monoFont.weight};
in
{
  flake.modules.homeManager.apps = { pkgs, ... }: {
    # Meld ignores the desktop's dark mode: its own setting defaults to light.
    dconf.settings."org/gnome/meld" = {
      prefer-dark-theme = true;
      style-scheme = "oblivion";
      use-system-font = false;
      custom-font = "${monoFont.family} ${weightName} ${toString (monoFont.pt pkgs)}";
    };
  };
}
