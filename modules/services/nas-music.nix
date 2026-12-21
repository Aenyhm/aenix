{
  # Credentials in /etc/nas-credentials, readable by root only: username= and password= lines
  flake.modules.nixos.nas-music = {
    fileSystems."/mnt/aenas2" = {
      device = "//192.168.1.34/music";
      fsType = "cifs";
      options = [
        "credentials=/etc/nas-credentials"
        "gid=users"
        "file_mode=0664"
        "dir_mode=0775"
        # Mounted on first access, released after 10 idle minutes. Away from home, an access fails
        # after 5 s instead of hanging, and the boot does not wait for the NAS.
        "noauto"
        "x-systemd.automount"
        "x-systemd.idle-timeout=600"
        "x-systemd.mount-timeout=5s"
        "nofail"
      ];
    };
    home-manager.sharedModules = [
      (
        { config, ... }:
        {
          home.file."Musique/aenas2".source = config.lib.file.mkOutOfStoreSymlink "/mnt/aenas2";
        }
      )
    ];
  };
}
