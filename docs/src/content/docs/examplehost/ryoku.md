---
title: "Ryoku"
description: Ryoku desktop on Wayland, SDDM, apps, what it owns against Home Manager.
---

`programs.ryoku` in `systems/x86_64-linux/exampleHost/ryoku.nix`, from the flake input `ryoku` ([Ryoku-on-NixOS](https://github.com/Ryoku-dev/Ryoku-on-NixOS)). The input has no `nixpkgs` follows: Ryoku's compositors, plugins and Quickshell must come from the package set it pins.

| Setting | Value | Why |
|---|---|---|
| `defaultCompositor` | `umbriel` | Hyprland and niri sessions stay available in SDDM |
| `binaryCache.enable` | `false` | No third-party substituter on the host; Ryoku builds locally |
| `updateFlake` | this repository | The Hub updates this flake |
| `/etc/nixos` | link to this repository | The Hub's app and time zone pages read `/etc/nixos`, hardcoded |
| `services.xserver.xkb.layout` | `fr` | Read by the SDDM greeter |
| `xdg.mime.defaultApplications` | `zen-beta.desktop` | Without a default, `xdg-open` takes the first `https` handler by name, whatever gets installed |
| `cogitator.workstation.desktop` | `external` | STC brings hardening and YubiKey, not a desktop |

Effective config (evaluated): SDDM on Wayland with the `ryoku` theme, default session `ryoku-umbriel`, `services.xserver.enable = false`, Pipewire with its PulseAudio layer, XDG portals, gvfs.

## Apps

| App | How |
|---|---|
| Ryoni, RyoManager, Ryoport | `programs.ryoku.apps.<name>.enable` |
| RyoFiles | Package with `doCheck = false`, in `environment.systemPackages`. Its tests compare `st_blocks` with file sizes and fail on the lz4-compressed ZFS build directory. The Hub shows it unticked; ticking it there breaks the build |
| Ryotunes | Not installed. Its Spotify player needs a Chromium that downloads Widevine into its profile; nixpkgs `chromium` and `google-chrome` do not |

## Ryoku against Home Manager

Ryoku rewrites some files at every login. A file Home Manager also owns makes its activation fail ("would be clobbered").

| File | Owner | Home Manager side |
|---|---|---|
| `fish/config.fish` | Ryoku | Config goes to `fish/user.fish`, which Ryoku sources last |
| `gtk-{3,4}.0/settings.ini` | Ryoku | No `gtk` block |
| `btop/btop.conf` | Ryoku | Disabled |

In fish, the prompt, colours, `eza` and `zoxide` come from Ryoku; the matching Home Manager integrations are off.

```bash
systemctl --user status ryoku-shell pipewire wireplumber
journalctl --user -b -u ryoku-shell
xdg-settings get default-web-browser
```
