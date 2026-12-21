{ config, ... }:
{
  flake.modules.homeManager.apps.imports = [ config.flake.modules.homeManager.bash ];

  flake.modules.homeManager.apps.programs.bash.shellAliases = {
    clipboard = "wl-copy";
    zed = "zeditor";
  };

  flake.modules.homeManager.bash =
    { pkgs, ... }:
    {
      programs.bash = {
        enable = true;
        shellAliases.ll = "ls -la";
        initExtra = ''
          source ${pkgs.git}/share/git/contrib/completion/git-prompt.sh
          PS1='\[\033[90m\]\t \[\033[01;32m\]\u@\h\[\033[00m\]:\[\033[01;34m\]\w\[\033[01;33m\]$(__git_ps1 " (%s)")\[\033[00m\]\$ '
        '';
      };
      # `uv tool install` puts its commands there.
      home.sessionPath = [ "$HOME/.local/bin" ];
    };
}
