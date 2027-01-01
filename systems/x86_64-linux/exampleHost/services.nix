{
  config,
  pkgs,
  ...
}: {
  # The Flatpak front end. Plasma used to pull it in; it is the only KDE
  # application kept on this host.
  environment.systemPackages = [pkgs.kdePackages.discover];

  sops.secrets."services/zrepl/ssh-key" = {};

  virtualisation.docker = {
    enable = true;
    storageDriver = "zfs";
  };

  security.protectKernelImage = true;

  systemd.coredump.settings.Coredump = {
    Storage = "none";
    ProcessSizeMax = 0;
  };

  services = {
    udev.packages = [pkgs.platformio-core.udev];
    flatpak.enable = true;
    zrepl = {
      enable = true;
      settings = {
        jobs = [
          {
            name = "storage2";
            type = "pull";
            root_fs = "rpool/backup/storage2";
            interval = "10m";
            connect = {
              type = "ssh+stdinserver";
              host = "storage2.retrohive.fr";
              # root, but no shell: storage2's authorized_keys pins this key
              # to `command="zrepl stdinserver desktop",restrict` (checked
              # 2026-11-20). Without that line the key is root on storage2.
              user = "root";
              port = 22;
              identity_file = config.sops.secrets."services/zrepl/ssh-key".path;
            };
            recv = {placeholder = {encryption = "inherit";};};
            pruning = {
              keep_receiver = [
                {
                  type = "grid";
                  grid = "7x1d(keep=all) | 3x30d";
                  regex = "^zrepl_.*";
                }
              ];
              keep_sender = [
                {
                  type = "last_n";
                  count = 10;
                  regex = "^zrepl_.*";
                }
              ];
            };
          }
        ];
      };
    };
    tailscale.enable = true;
    # On by default on a graphical host, and it brings 645 MiB of mbrola
    # voices for a screen reader (orca) that is off here.
    speechd.enable = false;
  };

  tabularium.exposure = {
    curl = {
      package = pkgs.curl;
      exposed = false;
      reason = "in the closure of tailscale through iproute2 and elfutils, not on its network path";
    };
    orca = {
      exposed = false;
      reason = "local screen reader, no network input";
    };
    pcscd = {
      exposed = false;
      reason = "local unix socket only, smart card reader";
    };
    pipewire = {
      exposed = false;
      reason = "local unix sockets only, no network module";
    };
    power-profiles-daemon = {
      exposed = false;
      reason = "system D-Bus only, power profiles";
    };
    udisks2 = {
      exposed = false;
      reason = "system D-Bus only, local disks";
    };
    upower = {
      exposed = false;
      reason = "system D-Bus only, battery state";
    };
  };
}
