{ defaultBrowser, ... }:
{
  # ~/.config/mimeapps.list overrides these, and stays writable for apps that register links
  flake.modules.nixos.base.xdg.mime.defaultApplications = {
    "text/plain" = "dev.zed.Zed.desktop";
    "text/markdown" = "dev.zed.Zed.desktop";
    "text/html" = "${defaultBrowser}.desktop";
    "x-scheme-handler/http" = "${defaultBrowser}.desktop";
    "x-scheme-handler/https" = "${defaultBrowser}.desktop";
    "audio/mpeg" = "org.gnome.Rhythmbox3.desktop";
    "audio/flac" = "org.gnome.Rhythmbox3.desktop";
    "video/mp4" = "vlc.desktop";
    "video/x-matroska" = "vlc.desktop";
  };

  flake.modules.homeManager.apps = { pkgs, ... }: {
    home.packages = with pkgs; [
      gimp
      libreoffice-qt
      # From Electron 44 a worker's request reaches Obsidian's request filter without a frame:
      # the filter throws, the indexing worker never loads and the vault is indexed at every start
      # TODO: remove once an Obsidian release reads the frame safely, or nixpkgs drops electron_43
      (obsidian.override { electron = electron_43; })
      rhythmbox
      spotify
      vlc
      wl-clipboard
    ];
  };
}
