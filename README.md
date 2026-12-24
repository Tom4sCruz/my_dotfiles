# My Dotfiles

Hyprland rices, one folder each. Every folder has the same layout and its own README with
what it needs and how to restore it.

| Rice | What it is |
|---|---|
| [`tauceti/`](tauceti) | Newest. A slim bar and floating panels over a painted wallpaper, lime for focus only, inspired by Marathon, with its own quickshell parts, lock screen and Neovim colorscheme. |
| [`jadeframe/`](jadeframe) | Black frame around the screen with popups sliding out of it, jade window borders, quickshell bar, lock screen, power menu and timer pill, plus the jadeframe Neovim colorscheme. |
| [`minimal-lime/`](minimal-lime) | The first one. A minimal quickshell bar and popups, lime window borders, with waybar / wofi / wlogout as fallbacks. |

## tauceti
| Desktop | Centre widget | Lock screen |
|---|---|---|
| ![tauceti: empty workspace](tauceti/screenshots/desktop.png) | ![tauceti: calendar and music panel](tauceti/screenshots/widget.png) | ![tauceti: lock screen with a typed password](tauceti/screenshots/lockscreen.png) |

## jadeframe
| Desktop | Centre widget + timer | Lock screen |
|---|---|---|
| ![jadeframe: empty workspace](jadeframe/screenshots/desktop.png) | ![jadeframe: calendar and music popup with the timer pill](jadeframe/screenshots/widget-timer.png) | ![jadeframe: lock screen with a typed password](jadeframe/screenshots/lockscreen.png) |

## minimal-lime
| Desktop | Centre widget | Lock screen |
|---|---|---|
| ![minimal-lime: empty workspace](minimal-lime/screenshots/desktop.png) | ![minimal-lime: calendar and music popup](minimal-lime/screenshots/widget.png) | ![minimal-lime: lock screen with a typed password](minimal-lime/screenshots/lockscreen.png) |

## Switch rice
Type `rice` in the app launcher (`SUPER+Tab`) and pick a screenshot, or use the terminal:
```sh
rice list                       # * marks the one in use
rice switch minimal-lime        # add --dry-run to only print what would change
```
[`bin/rice`](bin/rice) links every entry of `<rice>/.config/` into `~/.config` and of `<rice>/Home/` into `~`,
loads the rice's GTK settings, copies its missing wallpapers and restarts quickshell. If the new rice
does not start, it goes back to the previous one. Real files found in the way are moved to
`~/.local/state/rice/backup-<timestamp>/`.

- **The live config is this repo.** Editing `~/.config/hypr` edits the current rice's folder. Checking out
  another commit changes the desktop, and moving the repo breaks it (run `rice switch` again afterwards).
- What a rice does not have stays as it was: minimal-lime has no `nvim`, so it keeps jadeframe's.
- Open Qt/KDE apps and Neovim show the new theme once reopened. A running countdown is lost.
- Monitor rules and keybinds are in each rice's `hyprland.lua`, so change them in every rice.

## Add a rice
Copy an existing rice's `.config`, `Home` and `dconf-interface.ini` into a new folder. It is listed as soon as it has
`.config/quickshell/shell.qml` and `.config/hypr/hyprland.lua`; the picker shows its `screenshots/desktop.png`.
Its quickshell launcher needs the `rice` mode (`Launcher.qml`), or there is only the terminal to switch back with.

## Install on a new machine
```sh
git clone git@github.com:Tom4sCruz/my_dotfiles.git ~/src/Personal/my_dotfiles
cd ~/src/Personal/my_dotfiles
cp -a jadeframe/Home-src/Configs_Executables ~/src/Personal/
mkdir -p ~/.local/bin && cp -a jadeframe/Home-local-bin/. ~/.local/bin/
mkdir -p ~/.config/systemd && cp -a jadeframe/.config/systemd/. ~/.config/systemd/
systemctl --user daemon-reload  # applies the dunst.service mask (quickshell handles notifications)
bin/rice switch jadeframe       # run it inside Hyprland
```

## Syncing
`configs-to-git` (`jadeframe/Home-src/Configs_Executables/configs_to_git.sh`) saves what is not linked
(GTK settings, scripts, wallpapers in use) into the current rice's folder, then asks before committing
and pushing the whole repo.

The tag `rice-v1` is the repo before the split, with minimal-lime's files at the root.
