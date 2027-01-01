{
  lib,
  pkgs,
  inputs,
  config,
  ...
}: {
  imports = [
    inputs.stc.homeModules.cogitator-enginseer
    inputs.stc.homeModules.cogitator-desktop
    inputs.stc.homeModules.relics-yubikey-user
    inputs.sops-nix.homeManagerModules.sops
    inputs.pgpilot.homeModules.pgpilot
    inputs.stc.homeModules.relics-plasma-manager
    inputs.noosphere.homeModules.default
    inputs.notmuch-tv.homeManagerModules.default
    ./ssh.nix
    ./mail.nix
    ./minitel.nix
  ];

  stc = {
    cogitator = {
      enginseer.enable = true;
      desktop.enable = true;
    };
    relics = {
      yubikey.enable = true;
      plasmaManager.enable = true;
    };
  };
  pgpilot.pgpilot.enable = true;

  kuri.dank-shell.enable = true;

  programs.ghostty = {
    settings.copy-on-select = "clipboard";
    systemd.enable = true;
  };

  sops = {
    age.keyFile = "/etc/sops/age/keys.txt";
    defaultSopsFile = ../../../secrets/kuri_exampleHost.yaml;
    defaultSymlinkPath = "/run/user/1000/secrets";
    defaultSecretsMountPoint = "/run/user/1000/secrets.d";

    secrets = {
      "rbw/server" = {
        path = "${config.sops.defaultSymlinkPath}/rbw_server";
      };
      "workspace" = {
        path = "${config.sops.defaultSymlinkPath}/workspace";
      };
    };
  };

  home = {
    stateVersion = "24.11";

    username = "kuri";
    homeDirectory = "/home/kuri";

    keyboard = {
      layout = "fr";
    };
    sessionVariables = {
      EDITOR = "micro";
      MICRO_TRUECOLOR = 1;
      VISUAL = "micro";
    };
    language = {
      base = "fr_FR.UTF-8";
    };
    enableNixpkgsReleaseCheck = false;

    packages = with pkgs; [
      glibcLocales
      imagemagick
      folder-color-switcher
      catppuccin-kde
      dconf
      dconf-editor
      pinentry-qt
      ffmpeg
      dosbox-x
      transmission_4-qt
      heroic
      scummvm
      ryubing
      winetricks
      wineWow64Packages.staging
      appimage-run
      steam-run
      flatpak-builder
      appstream
      appstream-glib
      #rustdesk
      cargo-binstall
      kooha
      gparted
      cmatrix
      flameshot
      rustup
      gcc
      protonup-ng
      scanmem
      bonnie
      ueberzug
      docker-compose
      pavucontrol
      pulsemixer
      w3m
      (python3.withPackages (python-pkgs:
        with python-pkgs; [
          tqdm
          inquirerpy
          requests
        ]))
      #fido2-manage
      vesktop
      pcsx2
      herdr-desktop
      kuri.herdr-cockpit
      (writeShellScriptBin "rbw-wrapper" ''
        export RBW_EMAIL="$(cat ${config.sops.secrets."mail/address".path})"
        export RBW_SERVER="$(cat ${config.sops.secrets."rbw/server".path})"
        rbw config set email "$RBW_EMAIL"
        rbw config set base_url "$RBW_SERVER"
        exec ${pkgs.rbw}/bin/rbw "$@"
      '')

      # claude plugins
      nodejs_22
    ];

    file.".mailcap".source = ./mailcap;
  };

  xdg.configFile = {
    # cockpit looks for its scripts through this link; `cockpit doctor` fails
    # without it and offers to point it at a copy that ships a generic-linux binary.
    "cockpit/herdr".source = "${pkgs.kuri.herdr-cockpit}/share/cockpit/herdr";

    # No gtk block and no btop.conf: Ryoku's materializer rewrites
    # gtk-{3,4}.0/settings.ini and btop/btop.conf at every Ryoku login. A file
    # Home Manager also owns there makes its activation fail ("would be
    # clobbered") at the next boot.
    "btop/btop.conf".enable = false;

    # Same fight over fish/config.fish, which Ryoku owns. Ryoku's file sources
    # user.fish last and never writes it, so Home Manager's fish config goes
    # there. Without it the shell loses direnv, atuin, the ssh-agent socket and
    # the workspace secrets.
    "fish/config.fish".enable = false;
    "fish/user.fish".source = config.xdg.configFile."fish/config.fish".source;
  };

  fonts = {
    fontconfig.enable = true;
  };

  news = {
    display = "silent";
    json = lib.mkForce {};
    entries = lib.mkForce [];
  };

  # Ryoku's config.fish already sets up the fish colours from the Hub palette.
  # user.fish loads after it and would override them.
  catppuccin.fish.enable = false;

  systemd.user.targets.tray = {
    Unit = {
      Description = "Home Manager System Tray";
      Requires = ["graphical-session-pre.target"];
    };
  };

  services = {
    network-manager-applet.enable = true;
  };

  programs = {
    noosphere.enable = true;
    claude-code = {
      enable = true;
    };
    home-manager.enable = true;
    plasma = {
      workspace = {
        lookAndFeel = "Catppuccin-Mocha-Global";
        colorScheme = "CatppuccinMocha";
        iconTheme = "Papirus-Dark";
        cursor = {
          theme = "Catppuccin-Mocha-Dark-Cursors";
          size = 24;
        };
      };
    };
    git = {
      signing = {
        key = "52381C92A5071464F3160D257D4216D8BDDA9A09";
        signByDefault = true;
        format = null; # adopts new HM default (stateVersion < 25.05 uses "openpgp")
      };
      settings.user = {
        email = "guillaume@friloux.me";
        name = "Guillaume Friloux";
      };
    };
    # Ryoku's config.fish already sets these up (eza, zoxide as cd). user.fish
    # loads after it and would override each one.
    lsd.enableFishIntegration = false;
    zoxide.enableFishIntegration = false;
    fish = {
      enable = true;
      # mkForce: STC's enginseer profile puts its oh-my-posh init in shellInit
      # at normal priority, and it would replace Ryoku's starship prompt. This
      # also drops the ssh-agent module's SSH_AUTH_SOCK fallback, which
      # shellInitLast below sets unconditionally anyway.
      shellInit = lib.mkForce "";
      plugins = [
        {
          name = "nix-env";
          src = pkgs.fetchFromGitHub {
            owner = "lilyball";
            repo = "nix-env.fish";
            rev = "7b65bd228429e852c8fdfa07601159130a818cfa";
            sha256 = "RG/0rfhgq6aEKNZ0XwIqOaZ6K5S4+/Y5EEMnIdtfPhk=";
          };
        }
      ];
      functions = {
        envsource = ''
          for line in (cat $argv | grep -v '^#')
            set item (string split -m 1 '=' $line)
            set -gx $item[1] $item[2]
          end
        '';
      };
      shellAliases = {
        alot = "alot -n ~/.config/notmuch/default/config";
        rbw = "rbw-wrapper";
      };
      shellInitLast = ''
        envsource /run/user/1000/secrets/workspace
        set -gx SSH_AUTH_SOCK "/run/user/1000/ssh-agent"
      '';
    };
  };
}
