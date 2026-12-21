{ config, inputs, ... }:
{
  flake.modules.homeManager.apps.imports = [ config.flake.modules.homeManager.cli ];

  flake.modules.homeManager.cli = { pkgs, ... }: {
    # `, <command>` runs a command without installing it, `command not found` names its package.
    imports = [ inputs.nix-index-database.homeModules.nix-index ];
    programs.nix-index-database.comma.enable = true;

    home.packages = with pkgs; [
      curl
      ffmpeg
      jq
      tree
      wget
      zip
      unzip

      nixfmt
      nixfmt-tree # Provides treefmt.
      nixd # LSP for Zed

      devenv # Per-project toolchains at fixed versions, loaded by direnv on cd
      uv
    ];

    programs.direnv = {
      enable = true;
      nix-direnv.enable = true;
    };

    programs.htop.enable = true;
  };
}
