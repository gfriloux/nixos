---
title: "Ryoku"
description: Bureau Ryoku sous Wayland, SDDM, applications, ce qu'il possède face à Home Manager.
---

`programs.ryoku` dans `systems/x86_64-linux/exampleHost/ryoku.nix`, depuis l'input `ryoku` du flake ([Ryoku-on-NixOS](https://github.com/Ryoku-dev/Ryoku-on-NixOS)). L'input n'a pas de `follows` sur `nixpkgs` : les compositeurs, les plugins et le Quickshell de Ryoku doivent venir du jeu de paquets qu'il épingle.

| Réglage | Valeur | Pourquoi |
|---|---|---|
| `defaultCompositor` | `umbriel` | Les sessions Hyprland et niri restent proposées par SDDM |
| `binaryCache.enable` | `false` | Pas de substituter tiers sur la machine ; Ryoku est compilé localement |
| `updateFlake` | ce dépôt | Le Hub met à jour ce flake |
| `/etc/nixos` | lien vers ce dépôt | Les pages applications et fuseau horaire du Hub lisent `/etc/nixos`, en dur |
| `services.xserver.xkb.layout` | `fr` | Lu par l'écran de connexion SDDM |
| `xdg.mime.defaultApplications` | `zen-beta.desktop` | Sans valeur par défaut, `xdg-open` prend le premier gestionnaire `https` par ordre alphabétique, quel que soit le paquet qui l'installe |
| `cogitator.workstation.desktop` | `external` | STC apporte le durcissement et la YubiKey, pas de bureau |

Config effective (évaluée) : SDDM sous Wayland avec le thème `ryoku`, session par défaut `ryoku-umbriel`, `services.xserver.enable = false`, Pipewire avec sa couche PulseAudio, portails XDG, gvfs.

## Applications

| Application | Comment |
|---|---|
| Ryoni, RyoManager, Ryoport | `programs.ryoku.apps.<nom>.enable` |
| RyoFiles | Paquet avec `doCheck = false`, dans `environment.systemPackages`. Ses tests comparent `st_blocks` à la taille des fichiers et échouent sur le répertoire de build ZFS compressé en lz4. Le Hub l'affiche décoché ; le cocher là casse le build |
| Ryotunes | Non installé. Son lecteur Spotify exige un Chromium qui télécharge Widevine dans son profil ; ni `chromium` ni `google-chrome` de nixpkgs ne le font |

## Ryoku face à Home Manager

Ryoku réécrit certains fichiers à chaque connexion. Un fichier que Home Manager possède aussi fait échouer son activation (« would be clobbered »).

| Fichier | Propriétaire | Côté Home Manager |
|---|---|---|
| `fish/config.fish` | Ryoku | La config va dans `fish/user.fish`, que Ryoku charge en dernier |
| `gtk-{3,4}.0/settings.ini` | Ryoku | Pas de bloc `gtk` |
| `btop/btop.conf` | Ryoku | Désactivé |

Dans fish, le prompt, les couleurs, `eza` et `zoxide` viennent de Ryoku ; les intégrations Home Manager correspondantes sont coupées.

```bash
systemctl --user status ryoku-shell pipewire wireplumber
journalctl --user -b -u ryoku-shell
xdg-settings get default-web-browser
```
