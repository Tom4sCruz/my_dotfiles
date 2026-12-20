# My Dotfiles

Synced by `configs-to-git` (`Home-src/Configs_Executables/configs_to_git.sh`), which mirrors the live files here and commits/pushes.

## Layout
| Path in repo | Belongs at |
|---|---|
| `.config/<dir>` (hypr, kitty, waybar, wlogout, wofi, dunst, quickshell, gtk-3.0, gtk-4.0, nwg-look, xsettingsd, qt5ct, qt6ct, systemd/user) | `~/.config/<dir>` |
| `Home/.gtkrc-2.0` | `~/.gtkrc-2.0` |
| `dconf-interface.ini` | dconf `/org/gnome/desktop/interface/` (GTK theme, icons, cursor, dark mode, font) |
| `Home-local-bin/` | `~/.local/bin/` (symlinks to the scripts below) |
| `Home-src/Configs_Executables/` | `~/src/Personal/Configs_Executables/` |
| `Wallpapers/` | `~/Pictures/Wallpapers/` |

## Snapshots
Each finished rice is tagged (`rice-v1`, ...). To get one back without touching `main`:
```sh
git worktree add ../rice-v1 rice-v1
```

## Restore
Run from the repo root (or a snapshot worktree):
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
