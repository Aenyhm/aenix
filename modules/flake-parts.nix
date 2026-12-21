{ inputs, ... }:
{
  imports = [ inputs.flake-parts.flakeModules.modules ];

  # .desktop name
  _module.args.defaultBrowser = "brave-browser";

  _module.args.private = import "${inputs.private}/private.nix";
}
