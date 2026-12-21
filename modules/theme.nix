{ ... }:
let
  # AeTheme, dark only
  palette = {
    background = "#121110";
    lineBackground = "#1a1917"; # A line set apart from the background, such as the current one
    selection = "#36322d";
    selectionAccent = "#5b5237"; # The selected element of a list, a dark yellow
    gutter = "#615d57";
    comment = "#9a9184"; # Also dimmed text
    foreground = "#e9ddc4";
    yellow = "#d5af57";
    green = "#a8c06e";
    blue = "#83c0cc";
    purple = "#d7a4b6";
    red = "#f67a6c";
    orange = "#f29e5b";
    cyan = "#8dc2aa";
  };
in
{
  # The Mono variant keeps the Nerd Font icons one cell wide.
  _module.args.monoFont = rec {
    family = "JetBrainsMono Nerd Font Mono";
    weight = 100;
    px = 16;
    # For the apps that read points: a point is 1/72 inch, and Linux desktops count 96 px an inch, macOS 72.
    pt = pkgs: if pkgs.stdenv.hostPlatform.isDarwin then px else px * 72 / 96;
  };
  flake.modules.nixos.base = { pkgs, ... }: {
    fonts.packages = [ pkgs.nerd-fonts.jetbrains-mono ];
  };
  flake.modules.darwin.host-mac = { pkgs, ... }: {
    fonts.packages = [ pkgs.nerd-fonts.jetbrains-mono ];
  };

  _module.args.palette = palette;
  _module.args.paletteBareHex = builtins.mapAttrs (_: builtins.substring 1 (-1)) palette;
}
