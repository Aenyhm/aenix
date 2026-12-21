{ inputs, ... }:
{
  imports = [ inputs.flake-parts.flakeModules.modules ];

  # The .desktop file name, without its extension.
  _module.args.defaultBrowser = "brave-browser";

  _module.args.private = import "${inputs.private}/private.nix";
}
