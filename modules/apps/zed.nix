{
  config,
  monoFont,
  palette,
  ...
}:
let
  theme =
    name: appearance: p: with p; {
      inherit name appearance;
      style = {
        "editor.background" = background;
        "editor.foreground" = foreground;
        "editor.line_number" = gutter;
        "editor.active_line_number" = yellow;
        "editor.active_line.background" = lineBackground;
        "editor.document_highlight.read_background" = selection;

        warning = orange;
        "warning.border" = orange;
        "warning.background" = lineBackground;
        error = red;
        "error.border" = red;
        "error.background" = lineBackground;
        "scrollbar_thumb.background" = "${selection}aa";
        "ghost_element.selected" = selectionAccent;
        "ghost_element.hover" = selection;

        "terminal.background" = background;
        "terminal.foreground" = foreground;
        "terminal.ansi.red" = red;
        "terminal.ansi.green" = green;
        "terminal.ansi.yellow" = yellow;
        "terminal.ansi.blue" = blue;
        "terminal.ansi.magenta" = purple;
        "terminal.ansi.cyan" = cyan;

        players = [
          {
            cursor = yellow;
            selection = selection;
          }
        ];
        syntax = {
          constant.color = purple;
          comment = {
            color = comment;
            font_style = "italic";
          };
          keyword.color = yellow;
          string.color = green;
          type.color = blue;
        };
      };
    };
in
{
  flake.modules.homeManager.apps.imports = [ config.flake.modules.homeManager.zed ];

  flake.modules.homeManager.zed =
    {
      config,
      lib,
      osConfig,
      pkgs,
      ...
    }:
    let
      # nixd completes and documents the options of this host's config, aenix's own included.
      host =
        ''(builtins.getFlake "${config.home.sessionVariables.NH_FLAKE}").''
        + (if pkgs.stdenv.hostPlatform.isDarwin then "darwin" else "nixos")
        + ''Configurations."${osConfig.networking.hostName}"'';
    in
    {
      programs.zed-editor = {
        enable = true;
        # On macOS the app comes from Homebrew: Nix only writes its config.
        package = lib.mkIf pkgs.stdenv.hostPlatform.isDarwin null;
        themes.aetheme = {
          "$schema" = "https://zed.dev/schema/themes/v0.1.0.json";
          name = "AeTheme";
          author = "Aenyhm";
          themes = [
            (theme "AeTheme Dark" "dark" palette)
          ];
        };
        extensions = [
          "git-firefly"
          "html"
          "ini"
          "make"
          "nix"
          "sql"
          "terraform"
          "toml"
          "vue"
        ];
        # Zed also edits settings.json: each rebuild merges these keys into it. The file stays strict JSON,
        # without the comments and trailing commas Zed accepts: fromJSON refuses them.
        userSettings = lib.recursiveUpdate (builtins.fromJSON (builtins.readFile ./zed/settings.json)) {
          buffer_font_family = monoFont.family;
          buffer_font_weight = monoFont.weight;
          buffer_font_size = monoFont.px;
          terminal = {
            font_weight = monoFont.weight;
            font_size = monoFont.px;
          };
          lsp.nixd.settings.options = {
            system.expr = "${host}.options";
            home-manager.expr = "${host}.options.home-manager.users.type.getSubOptions []";
          };
        };
        userKeymaps = builtins.fromJSON (builtins.readFile ./zed/keymap.json);
      };
    };
}
