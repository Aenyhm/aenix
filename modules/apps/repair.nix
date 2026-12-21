{
  flake.modules.homeManager.apps =
    { pkgs, ... }:
    {
      home.packages = [
        (pkgs.writeShellApplication {
          name = "repair";
          # Reads the whole store: niced so the desktop stays usable.
          text = ''
            sudo nice -n 19 nix-store --verify --check-contents --repair
          '';
        })
      ];
    };
}
