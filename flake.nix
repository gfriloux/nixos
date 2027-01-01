{
  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-26.11";
    home-manager = {
      url = "github:nix-community/home-manager/release-26.11";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    stc = {
      url = "github:gfriloux/stc";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.home-manager.follows = "home-manager";
    };
    sops-nix = {
      url = "github:Mic92/sops-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    disko = {
      url = "github:nix-community/disko";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    snowfall-lib = {
      url = "github:snowfallorg/lib";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    pgpilot = {
      url = "github:gfriloux/pgpilot";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    dms = {
      url = "github:AvengeMedia/DankMaterialShell/stable";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    astropath = {
      url = "github:gfriloux/astropath";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    noosphere.url = "github:gfriloux/noosphere";
    tabularium = {
      url = "github:gfriloux/tabularium";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.stc.follows = "stc";
    };
    notmuch-tv = {
      url = "github:gfriloux/notmuch-tv";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.home-manager.follows = "home-manager";
    };
    # No nixpkgs follows: Ryoku's Hyprland, its plugins and its Quickshell
    # must come from the package set it pins, or the plugin ABI breaks.
    ryoku.url = "github:Ryoku-dev/Ryoku-on-NixOS";
  };

  outputs = inputs:
    inputs.snowfall-lib.mkFlake {
      systems = ["x86_64-linux"];
      inherit inputs;

      src = ./.;

      # Steam on exampleHost is unfree. The system sets nixpkgs.config itself,
      # but the standalone homeConfigurations get pkgs from snowfall's channels
      # and never see it; CI evaluates them on their own.
      channels-config.allowUnfree = true;

      snowfall = {
        root = ./.;

        namespace = "kuri";

        meta = {
          name = "kuri";
          title = "Adeptus Mechanicus";
        };
      };
    };
}
