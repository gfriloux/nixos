{inputs, ...}: {
  imports = [inputs.ryoku.nixosModules.default];

  programs.ryoku = {
    enable = true;
    defaultCompositor = "umbriel";
    # Off: it would add a third-party Cachix substituter to nix.settings for
    # the whole host. The price is building Ryoku's closure locally.
    binaryCache.enable = false;
    updateFlake = "/home/kuri/Apps/github/gfriloux/nixos";
  };

  # The Hub's app and time zone pages ignore updateFlake and read /etc/nixos,
  # hardcoded. Without this link they fail with "Could not read Ryoku app
  # settings". L, not L+: L+ would delete a real directory found there.
  systemd.tmpfiles.rules = [
    "L /etc/nixos - - - - /home/kuri/Apps/github/gfriloux/nixos"
  ];

  # The Plasma relic used to set this. Ryoku's SDDM greeter reads it, and
  # without it the login screen types in QWERTY.
  services.xserver.xkb.layout = "fr";
}
