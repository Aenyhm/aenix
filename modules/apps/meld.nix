{ monoFont, ... }:
{
  # Meld ignores the desktop's dark mode: its own setting defaults to light
  flake.modules.homeManager.apps.dconf.settings."org/gnome/meld" = {
    prefer-dark-theme = true;
    style-scheme = "oblivion"; # a dark text scheme, which also switches its diff colours to dark
    use-system-font = false;
    custom-font = "${monoFont} Light 12"; # 12 points = 16 px
  };
}
