{
  flake.modules.nixos.docker = {
    virtualisation.docker = {
      enable = true;
      enableOnBoot = false; # The daemon starts at the first docker command.
    };

    # Runs arm64 images through QEMU, for the work's arm64 Lambda layers. Containers do not see
    # /nix/store: only a static emulator runs inside them.
    boot.binfmt = {
      emulatedSystems = [ "aarch64-linux" ];
      preferStaticEmulators = true;
    };
  };
}
