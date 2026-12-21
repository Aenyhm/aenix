{
  config,
  inputs,
  private,
  ...
}:
let
  inherit (config.flake.modules) darwin homeManager;
in
{
  # Nix leaves the second account alone: it only gets the shared apps.
  flake.modules.darwin.host-mac =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    {
      nixpkgs.hostPlatform = "aarch64-darwin";
      networking.hostName = "aenyhm-mac";
      # nix-darwin's own counter, at its value on install: never change it.
      system.stateVersion = 7;
      system.primaryUser = "fabien";

      environment.systemPackages = [
        pkgs.bashInteractive
        pkgs.nh
      ];
      # brew comes after Nix in the PATH: Nix wins when both provide a command.
      environment.systemPath = lib.mkAfter [ "${config.homebrew.prefix}/bin" ];
      # Allowed as login shell, set once with chsh
      environment.shells = [ pkgs.bashInteractive ];

      # nix-darwin drives Homebrew but does not install it.
      homebrew = {
        enable = true;
        # Uninstalls the casks and formulae not listed, so an app installed with brew is removed at the next switch.
        # The upgrade skips the apps that update themselves, unless their cask is greedy.
        onActivation = {
          autoUpdate = true;
          upgrade = true;
          cleanup = "uninstall";
        };
      };

      users.users.fabien.home = "/Users/fabien";
      home-manager.users.fabien = {
        imports = with homeManager; [
          bash
          cli
          git
          ghostty
          ssh
          update
          zed
        ];
        # nix-darwin's stateVersion is its own counter, not a release, so this one is set by hand.
        home.stateVersion = "26.05";
        programs.git.settings.user = {
          name = "Aenyhm";
          email = private.emails.aenyhm;
        };
        # GNU ls, for the colours
        home.packages = [ pkgs.coreutils ];
        programs.bash.shellAliases.ls = "ls --color=tty";
        programs.bash.initExtra = ''eval "$(dircolors -b)"'';
      };
    };

  flake.darwinConfigurations.aenyhm-mac = inputs.nix-darwin.lib.darwinSystem {
    specialArgs = { inherit inputs; };
    modules = [ darwin.host-mac ];
  };
}
