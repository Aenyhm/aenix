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
      obsidian
      rhythmbox
      spotify
      vlc
      wl-clipboard
    ];
  };
}
