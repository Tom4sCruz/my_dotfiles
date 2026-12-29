# tauceti

A slim bar and sharp-cornered panels, 4 px from the screen edges, over a painted wallpaper. Lime (`#c0fe04`)
marks where you are and nothing else. The colours and snappy motion are inspired by Bungie's
Marathon; the icons and logo are original. Built on jadeframe: Hyprland (Lua config)
and quickshell.

- **Bar** (`quickshell/`): tau button (opens the launcher), workspaces with a dot per window, a free slot
  whose thin cross adds a workspace, clock, CPU load of the last minute as lines, bluetooth, volume, wifi, battery. The panels for calendar/music, quick
  controls, todo list, wifi, audio and battery open beside it, block by block.
- **Levels** have 20 steps with a lime head: volume, brightness, night light. Muted is hollow amber.
- **Notifications**: bottom right, coloured by urgency, with the time left as a line. Hovering starts
  the countdown over; critical ones stay until clicked.
- **Workspaces**: the lime block is built and taken apart in slabs, like every panel. The special workspace
  (`SUPER+S`) gets an "S" in a softer version of Traxus orange, from Marathon. Windows and
  workspaces switch at once, without Hyprland animations.
- **Timer**: a yellow block at the top middle while a countdown runs. Click to pause, minus to tuck it away
  (a yellow icon under the bar's date brings it back), cross to stop it.
- **Power menu** (`SUPER+SHIFT+Q`): S sleeps and L locks at once. R (reboot) and P (power off) have to be
  held for 0.7 s, by key or mouse. The same goes for the two buttons on the lock screen.
- **Launcher** (`SUPER+Tab`): apps, `/` for symbols, `rice` to switch rice, next to Marathon's ship and its asteroid in
  braille dots.
- **Lock screen**: large clock and one slot per typed character, with a thin cross in the empty ones.
- **Terminal and Neovim**: kitty and the `tauceti` colorscheme share one palette, with the
  [faction colours](#faction-colours) of Marathon as accents. LazyVim, whose start page
  plays the glyph of Marathon's loading animation, a worm that turns into a moth (Bungie's design, shapes from
  [Jairus Joer's recreation](https://jairusjoer.com/exploring/)).
- **Shell prompt** (`kitty/prompt.zsh`): a readout on its own line, `DIR` `GIT` `ENV` `RUN` `ERR`, with the values as
  blocks. Lime is the folder, red a failed command. The cursor stays a block there too.

## Faction colours
Sampled from the faction badges in the menus of Bungie's Marathon (so approximate), and lifted where they were
too dark for text on `#0e0e11`. Lime stays out of code: it is the cursor and the selected item.

| Faction | In the game | Here | Terminal | Code in Neovim |
|---|---|---|---|---|
| Arachne | `#e60408` | `#ff3336` | red | errors and deletions only |
| NuCaloric | `#e11e62` | `#ff4a85` | light red | numbers, constants |
| Traxus | `#e45707` | `#ff6a13`, lighter `#ffa566` | yellow, light yellow | keywords; warnings, search |
| CyberAcme | `#00bc20` | `#12c832` | green | modules, additions |
| Sekiguchi | `#69eea6` | `#69eea6` | cyan | strings |
| MIDA | `#fc8afd`, `#bd6de2` | the same | light magenta, magenta | functions, builtins |

No faction is blue: that slot is a periwinkle, and types are the slate of the game's menus.

## Screenshots
| Desktop | Centre widget | Lock screen |
|---|---|---|
| ![Empty workspace](screenshots/desktop.png) | ![Calendar and music panel](screenshots/widget.png) | ![Lock screen with a typed password](screenshots/lockscreen.png) |

| Launcher | Power menu |
|---|---|
| ![App launcher](screenshots/launcher.png) | ![Power menu](screenshots/power.png) |

## Needs
What [jadeframe needs](../jadeframe/README.md#needs), with other fonts: JetBrainsMono Nerd Font, and Archivo for
titles and numbers. Archivo is not in pacman, so get the variable font from Google Fonts:
```sh
mkdir -p ~/.local/share/fonts/Archivo && cd ~/.local/share/fonts/Archivo
curl -fL -o 'Archivo[wdth,wght].ttf' 'https://github.com/google/fonts/raw/main/ofl/archivo/Archivo%5Bwdth%2Cwght%5D.ttf'
fc-cache
```
Without them the shell falls back to RobotoMono Nerd Font.

The glyph on Neovim's start page has its own one-character font. Without it the squares are smaller:
```sh
cp ~/src/Personal/my_dotfiles/tauceti/fonts/TaucetiDot.ttf ~/.local/share/fonts/ && fc-cache
```

The prompt needs zsh and this line at the end of `~/.zshrc`. Rices without a prompt of their own keep the usual one:
```sh
[[ ! -r $RICE_PROMPT ]] || source "$RICE_PROMPT"
```

## Layout
Same as [jadeframe](../jadeframe/README.md#layout), plus:

| Path in this folder | What it is |
|---|---|
| `.config/quickshell/Theme.qml` | Every colour, size, timing and wallpaper path. `gap` and `radius` have a twin in `hypr/hyprland.lua` (`gaps_out`, `rounding`) |
| `.config/quickshell/` `FloatPanel`, `Assemble`, `LevelBar`, `BlockButton`, `LineIcon` + `icons.js` | The building blocks the panels are made of |
| `.config/kitty/tauceti-kitty.conf` | Terminal colours, included on the last line of `kitty.conf` |
| `design/index.html` | The first concept, still with rounded corners: clickable desktop, UI board, motion studies. Open it in a browser |
| `quickshell-demo/` | Every animation in one window: `qs -p ~/src/Personal/my_dotfiles/tauceti/quickshell-demo` |
| `art/ship.py` | Draws the launcher's ship in braille dots: writes `.config/quickshell/ship.js` (needs `python-pillow`, `python-numpy`) |
| `wallpaper/paintwall.py` | Paints any image as oil or anime (needs `python-numpy`, `python-opencv`) |

## Wallpapers
| Where | File in `~/Pictures/Wallpapers/` | Source |
|---|---|---|
| Desktop | `Marathon/oil/1.png` | Source not known; painted with `paintwall.py --style oil` |
| Lock screen | `Marathon/3.jpg` | [wallhaven 9oxpy8](https://wallhaven.cc/w/9oxpy8) |

Both belong to their artists. The ship in the launcher is drawn from a Marathon picture (not included), with an invented tip; the design is
Bungie's. `wallpaper/coast-anime.png` is the first, original wallpaper. The paths are set
in `.config/quickshell/Theme.qml` (`wallpaper`, `lockWallpaper`).

## Restore
See [Switch rice](../README.md#switch-rice) and [Install on a new machine](../README.md#install-on-a-new-machine)
in the main README.
