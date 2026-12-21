{
  config,
  inputs,
  private,
  defaultBrowser,
  ...
}:
let
  hm = config.flake.modules.homeManager;
in
{
  flake.modules.nixos.fnouaillat = {
    aenix.users.fnouaillat = {
      fullName = "Fabien Nouaillat";
      email = private.emails.fnouaillat;
      homeModules = with hm; [
        apps
        fnouaillat
      ];
      launchers = [
        "com.mitchellh.ghostty"
        "md.obsidian.Obsidian"
        "dev.zed.Zed"
        defaultBrowser
        "slack"
      ];
    };
    users.users.fnouaillat.extraGroups = [ "docker" ];
  };

  flake.modules.homeManager.fnouaillat =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    {
      # The default key is the work one, the personal one sits beside it.
      programs.ssh.settings.github-aenyhm.identityFile = "~/.ssh/id_ed25519_aenyhm";

      home.packages = with pkgs; [
        # The official .deb, repackaged, without Cowork, an agent in a QEMU VM
        (callPackage "${inputs.claude-desktop}/package.nix" { withCowork = false; })
        awscli2
        dbeaver-bin
        dbmate
        go
        opentofu
        postgresql
        # TODO: plain secretspec once devenv no longer ships its own copy (0.21.0 in devenv 2.4)
        (lib.hiPrio secretspec)
        slack
        ssm-session-manager-plugin # aws ssm start-session, for the bastion tunnel
        terragrunt
      ];

      # pgAdmin, for its graphical EXPLAIN and completion: its server runs on 127.0.0.1:5050, and its
      # launcher opens it in a Brave app window.
      systemd.user.services.pgadmin = {
        Unit.Description = "pgAdmin";
        Service.ExecStart = "${pkgs.pgadmin4-desktopmode}/bin/pgadmin4";
        Install.WantedBy = [ "default.target" ];
      };
      xdg.desktopEntries.pgadmin = {
        name = "pgAdmin";
        exec = "brave --app=http://127.0.0.1:5050";
        icon = "server-database";
        categories = [ "Development" ];
        # The class Brave gives its app window, so the taskbar groups it under this launcher.
        settings.StartupWMClass = "brave-127.0.0.1__-Default";
      };

      # ~/sync/work is the work Syncthing folder. The link points into it: Syncthing copies a link as a
      # link, without its target.
      home.file.".claude".source =
        config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/sync/work/claude-config";
      home.activation.claudeConfigDir = lib.hm.dag.entryBefore [ "writeBoundary" ] ''
        mkdir -p "$HOME/sync/work/claude-config"
      '';
      # Baloo skips hidden folders such as ~/.claude, but not this target: it indexed each transcript
      # again at every message, over 100 GB written a day.
      programs.plasma.configFile.baloofilerc.General."exclude folders" = {
        value = "$HOME/sync/work/claude-config/";
        shellExpand = true;
      };
      # SSO profiles, no credential: the SSO cache and tokens stay in ~/.aws/sso and ~/.aws/cli.
      home.file.".aws/config".source =
        config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/sync/work/env/aws-config";
      # Work secrets live in the KDE keyring, read by `secretspec run -P <profile>` from a repo's secretspec.toml.
      xdg.configFile."secretspec/config.toml".text = ''
        [defaults]
        provider = "keyring"
      '';
      # Claude in Chrome, the extension Claude Code drives the browser with
      programs.brave.extensions = [ { id = "fcoeoabgfenejglbffodgkkbkcdhcgfn"; } ];

      home.sessionPath = [ "$HOME/sync/work/scripts" ];
      # The bytecode cache goes there rather than in __pycache__ folders of the source trees.
      home.sessionVariables.PYTHONPYCACHEPREFIX = "${config.xdg.cacheHome}/python";
      programs.bash.initExtra = ''
        if [ -f ~/sync/work/scripts/aliases.sh ]; then . ~/sync/work/scripts/aliases.sh; fi
        # vite-plus, installed by its own script
        if [ -f ~/.config/vite-plus/env ]; then . ~/.config/vite-plus/env; fi
      '';
    };
}
