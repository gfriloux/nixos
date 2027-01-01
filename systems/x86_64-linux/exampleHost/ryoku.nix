{inputs, ...}: {
  imports = [inputs.ryoku.nixosModules.default];

  # defaultCompositor is left unset on purpose: null keeps Plasma as the
  # session SDDM preselects. Ryoku only adds its Hyprland / niri entries.
  programs.ryoku = {
    enable = true;
    # Off: it would add a third-party Cachix substituter to nix.settings for
    # the whole host. The price is building Ryoku's closure locally.
    binaryCache.enable = false;
  };

  # Plasma's and niri's NixOS modules both set this with mkDefault, which is
  # an evaluation error once the two are enabled together.
  services.displayManager.defaultSession = "plasma";
}
