{
  flake.modules.nixos.boot = {
    boot.loader = {
      efi.canTouchEfiVariables = true;
      grub = {
        enable = true;
        devices = [ "nodev" ];
        efiSupport = true;
        configurationLimit = 10;
      };
    };
    # Compresses pages in RAM before they reach the disk swap.
    boot.zswap.enable = true;
    # sched-ext scheduler, as on CachyOS: the desktop keeps the CPU when other programs load every core.
    services.scx-loader = {
      enable = true;
      config.default_sched = "scx_lavd";
    };

    # Suspend to RAM only: the NVIDIA driver resumes badly from hibernation.
    systemd.sleep.settings.Sleep = {
      AllowHibernation = false;
      AllowHybridSleep = false;
      AllowSuspendThenHibernate = false;
    };
  };
}
