let
  experimental-features = [
    "nix-command"
    "flakes"
  ];
in
{
  flake.modules.darwin.host-mac.nix.settings = { inherit experimental-features; };

  flake.modules.nixos.nix = {
    nix.settings = { inherit experimental-features; };
    # Hard-links the identical files of each path added to the store.
    nix.settings.auto-optimise-store = true;

    # nh's cleaner also removes old home-manager generations, which nix.gc keeps.
    programs.nh = {
      enable = true;
      clean = {
        enable = true;
        dates = "weekly";
        extraArgs = "--keep-since 15d --keep 10 --no-direnv"; # keeps the project environments
      };
    };
  };
}
