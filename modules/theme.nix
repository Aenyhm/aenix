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
  _module.args.monoFont = "JetBrainsMono Nerd Font Mono";

  _module.args.palette = palette;
  _module.args.paletteBareHex = builtins.mapAttrs (_: builtins.substring 1 (-1)) palette;
}
