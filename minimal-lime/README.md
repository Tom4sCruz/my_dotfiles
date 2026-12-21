# minimal-lime

The rice before the December 2026 redesign: a minimal quickshell bar and popups on a dark
background, with lime (`#98f329`) window borders. waybar, wofi and wlogout are kept as
fallbacks for when quickshell is not running. Frozen here; it is no longer synced
(`configs-to-git` now updates [`../jadeframe`](../jadeframe)). Tag `rice-v1` holds the same
files at the repo root, as they were before the split.

## Screenshots
| Desktop | Centre widget | Lock screen |
|---|---|---|
| ![Empty workspace](screenshots/desktop.png) | ![Calendar and music popup](screenshots/widget.png) | ![Lock screen with a typed password](screenshots/lockscreen.png) |

## Layout
| Path in this folder | Belongs at |
|---|---|
| `.config/<dir>` (hypr, kitty, waybar, wlogout, wofi, dunst, quickshell, gtk-3.0, gtk-4.0, nwg-look, xsettingsd, qt5ct, qt6ct, systemd/user) | `~/.config/<dir>` |
| `Home/.gtkrc-2.0` | `~/.gtkrc-2.0` |
| `dconf-interface.ini` | dconf `/org/gnome/desktop/interface/` (GTK theme, icons, cursor, dark mode, font) |
| `Home-local-bin/` | `~/.local/bin/` (symlinks to the scripts below) |
| `Home-src/Configs_Executables/` | `~/src/Personal/Configs_Executables/` |
| `Wallpapers/` | `~/Pictures/Wallpapers/` |

## Restore
Run from this folder (`cd minimal-lime`):
```sh
cp -a .config/. ~/.config/
cp -a Home/.gtkrc-2.0 ~/
dconf load /org/gnome/desktop/interface/ < dconf-interface.ini
mkdir -p ~/src/Personal && cp -a Home-src/Configs_Executables ~/src/Personal/
mkdir -p ~/.local/bin && cp -a Home-local-bin/. ~/.local/bin/
mkdir -p ~/Pictures && cp -a Wallpapers ~/Pictures/
systemctl --user daemon-reload   # applies the dunst.service mask (quickshell handles notifications)
```
Copying over `~/.config` leaves a newer rice's extra files in place, so delete those directories first for a clean restore.
