# jadeframe

The current rice (December 2026 redesign). A black frame wraps the screen and the bar, and every
popup slides out of that frame with the same rounded shape. Windows get jade (`#1dd79d`) borders.
Built on Hyprland (Lua config) and quickshell.

- **Bar + frame** (`quickshell/`): workspaces, clock, battery, wifi, bluetooth, volume. Popups for
  calendar/music, quick controls, todo list, wifi, audio and battery dock onto the frame.
- **OSD and notifications** come out of the frame's edge; the volume/brightness OSD pushes the
  timer pill down while it is out.
- **Timer pill**: hangs under the top border while a countdown runs. Click to pause, minus to
  tuck it away (a yellow dot under the bar's date brings it back), cross to stop the timer.
- **Power menu** (`SUPER+SHIFT+Q`): sleep / lock / reboot / power off, with S / L / R / P keys.
- **Lock screen**: wallpaper, thin 24-hour clock, a frosted-glass password bar, a media
  pill and reboot / power-off buttons. Spaces typed into the password field are ignored, so the
  key that wakes the screen does not end up in the password.
- **Neovim**: LazyVim with the `jadeframe` colorscheme (matches kitty) and a dashboard with a
  generated Braille black hole (`nvim/scripts/blackhole.py`).

## Screenshots
| Desktop | Centre widget + timer | Lock screen |
|---|---|---|
| ![Empty workspace](screenshots/desktop.png) | ![Calendar and music popup with the timer pill](screenshots/widget-timer.png) | ![Lock screen with a typed password](screenshots/lockscreen.png) |

## Needs
Hyprland with Lua config support, quickshell, hypridle, kitty, yazi, neovim (LazyVim),
playerctl, brightnessctl, wpctl (pipewire), grim/slurp (screenshot scripts),
RobotoMono Nerd Font and Adwaita Sans (lock-screen clock).

## Layout
| Path in this folder | Belongs at |
|---|---|
| `.config/<dir>` (hypr, quickshell, kitty, nvim, yazi, gtk-3.0, gtk-4.0, nwg-look, xsettingsd, qt5ct, qt6ct, systemd/user) | `~/.config/<dir>` |
| `Home/.gtkrc-2.0` | `~/.gtkrc-2.0` |
| `dconf-interface.ini` | dconf `/org/gnome/desktop/interface/` (GTK theme, icons, cursor, dark mode, font) |
| `Home-local-bin/` | `~/.local/bin/` (symlinks to the scripts below) |
| `Home-src/Configs_Executables/` | `~/src/Personal/Configs_Executables/` (includes `configs_to_git.sh`, which syncs this folder) |
| `Wallpapers/` | `~/Pictures/Wallpapers/` (only the two wallpapers in use; credits in `Lockscreen/SOURCES.txt`) |

## Restore
Run from this folder (`cd jadeframe`):
```sh
cp -a .config/. ~/.config/
cp -a Home/.gtkrc-2.0 ~/
dconf load /org/gnome/desktop/interface/ < dconf-interface.ini
mkdir -p ~/src/Personal && cp -a Home-src/Configs_Executables ~/src/Personal/
mkdir -p ~/.local/bin && cp -a Home-local-bin/. ~/.local/bin/
mkdir -p ~/Pictures && cp -a Wallpapers ~/Pictures/
systemctl --user daemon-reload   # applies the dunst.service mask (quickshell handles notifications)
```
Copying over `~/.config` leaves another rice's extra files in place, so delete those directories first for a clean restore.
The wallpaper paths are set in `.config/quickshell/Theme.qml` (`wallpaper`, `lockWallpaper`).
