{
  config,
  private,
  defaultBrowser,
  ...
}:
let
  hm = config.flake.modules.homeManager;
in
{
  flake.modules.nixos.aenyhm = {
    aenix.users.aenyhm = {
      fullName = "Aenyhm";
      email = private.emails.aenyhm;
      homeModules = with hm; [
        apps
        aenyhm
        gaming
      ];
      launchers = [
        "com.mitchellh.ghostty"
        "dev.zed.Zed"
        "md.obsidian.Obsidian"
        defaultBrowser
        "spotify"
        "signal"
        "info.mumble.Mumble"
        "steam"
        "io.github.Faugus.faugus-launcher"
      ];
    };
  };

  flake.modules.homeManager.aenyhm = { pkgs, ... }: {
    home.packages = with pkgs; [
      # speexdsp built against FFTW plans its FFTs inside PipeWire's realtime thread, over its CPU time
      # limit: the kernel kills Mumble at the first microphone frame. The built-in FFT avoids it.
      # TODO: plain mumble once it starts with nixpkgs' speexdsp (Mumble 1.5.939, speexdsp 1.2.1)
      (mumble.override { speexdsp = speexdsp.override { withFftw3 = false; }; })
      soundconverter
      wineWow64Packages.stable
    ];

    programs.zed-editor.extensions = [
      "c3"
      "odin"
    ];
  };
}
