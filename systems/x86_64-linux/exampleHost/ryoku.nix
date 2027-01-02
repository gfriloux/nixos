{
  inputs,
  pkgs,
  ...
}: {
  imports = [inputs.ryoku.nixosModules.default];

  programs.ryoku = {
    enable = true;
    defaultCompositor = "umbriel";
    # Off: it would add a third-party Cachix substituter to nix.settings for
    # the whole host. The price is building Ryoku's closure locally.
    binaryCache.enable = false;
    updateFlake = "/home/kuri/Apps/github/gfriloux/nixos";
    apps = {
      ryoni.enable = true;
      ryomanager.enable = true;
      ryoport.enable = true;
      hikari.enable = true;
    };
  };

  # RyoFiles comes from here, not from apps.ryofiles: the module takes its own
  # package and offers no override. Its tests compare st_blocks with file
  # sizes, and the Nix build directory is on lz4-compressed ZFS, so they fail.
  # The Hub therefore shows RyoFiles as unticked.
  environment.systemPackages = [
    (inputs.ryoku.packages.${pkgs.stdenv.hostPlatform.system}.ryofiles.overrideAttrs {doCheck = false;})
    # Ryoku's hikari package ships no store engine (only its AppImage does),
    # and hikarid looks for them on PATH. Without this the Epic sign-in fails
    # with "legendary not found".
    pkgs.legendary-gl
  ];

  # Ryoku installs tesseract for its screenshot OCR, with no option to decline.
  # nixpkgs ships it with every language model, 1 GiB of them. Ryoku's own
  # installer image narrows it the same way.
  nixpkgs.overlays = [
    (_: prev: {
      tesseract = prev.tesseract.override {enableLanguages = ["eng" "fra" "osd"];};
      # quickemu carries its own qemu, built with smbdSupport. Ryoku's "vm"
      # set also installs the plain one: the same 990 MiB twice. With this
      # both resolve to quickemu's build, which the binary cache has.
      qemu = prev.qemu.override {smbdSupport = true;};
    })
  ];

  # Without a default, xdg-open picks the first https handler by name. Any
  # package shipping one that sorts before zen-beta.desktop takes the links:
  # DMS's dms-open.desktop did, and they vanished without an error.
  xdg.mime.defaultApplications = {
    "x-scheme-handler/http" = "zen-beta.desktop";
    "x-scheme-handler/https" = "zen-beta.desktop";
    "text/html" = "zen-beta.desktop";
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
