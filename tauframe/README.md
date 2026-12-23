# tauframe

**Status: design and demo, not installable yet.** The next rice, built on jadeframe. The frame is
gone: a slim bar and every popup float as rounded rectangles over a painted wallpaper. Lime
(`#c0fe04`) marks focus and nothing else. The colours and snappy motion are inspired by Bungie's
Marathon; the wallpaper, icons and logo are original.

| Path | What it is |
|---|---|
| `design/index.html` | Concept page: clickable desktop, UI board, motion studies. Open it in a browser |
| `quickshell-demo/` | Every animation in one window. It can run beside the current shell |
| `tauframe-kitty.conf` | Terminal colours |
| `wallpaper/coast-anime.png` | The wallpaper, 2560 x 1440 |
| `wallpaper/paintwall.py` | Paints any image as oil or anime (needs `python-numpy`, `python-opencv`) |

## Try the demo
```sh
qs -p ~/src/Personal/my_dotfiles/tauframe/quickshell-demo
```
Needs Qt 6.7 or newer. The contents were tested in plain Qt on Windows. `shell.qml` has not been
run under Quickshell yet, so check that first.

## Before porting
`configs-to-git` copies the live config into the folder named by `RICE=`. Sync jadeframe one last
time, then set `RICE=tauframe` in `~/src/Personal/Configs_Executables/configs_to_git.sh` **before**
editing `~/.config`. Otherwise the next sync overwrites `jadeframe/`. The script only replaces
`.config`, `Home*`, `Wallpapers` and `dconf-interface.ini`, so the files above are left alone.

## Port checklist
Work in `~/.config`, in this order. Take components from `quickshell-demo/`.

- [ ] `Theme.qml`: values from the demo's `Tokens.qml` (lime focus, gap 10, radius 10 for panels and 8 for controls). Keep the red, blue and amber roles.
- [ ] `Bar.qml`, `FrameReserve.qml`: drop the frame. The bar stays 34 px wide, with 10 px margins and radius 10.
- [ ] `Workspaces.qml`: lime indicator, burn-out trail, one dot per window (`WorkspaceStrip.qml`).
- [ ] `DockedPopup.qml`, `BorderTab.qml`, `TabBody.qml`: replace the joined shapes with `FloatPanel.qml`, 10 px from the bar or screen edge, opened with `Assemble.qml`.
- [ ] `TimerPill.qml`: float top right.
- [ ] `Osd.qml`, `DotBar.qml`: 20 steps with a lime head (`LevelBar.qml`), floating at the top.
- [ ] `Notifications.qml`: bottom right, with header strip and countdown line (`NoteCard.qml`).
- [ ] `SquareButton.qml`, `ToggleButton.qml`: radius 8 and corner brackets on hover (`BlockButton.qml`).
- [ ] Icons: `LineIcon.qml` and `icons.js`.
- [ ] `PowerMenu.qml`: S and L act at once, R and P need a 0.7 s hold.
- [ ] `LockContent.qml`: large clock on the left, password glyphs in soft slots.
- [ ] `hypr/hyprland.lua`: `rounding = 10`, `gaps_out = 10`, `gaps_in = 5` (it counts per window, so 10 between two), `active_border = "rgba(c0fe04ff)"`.
- [ ] `kitty/kitty.conf`: copy `tauframe-kitty.conf` beside it and put `include tauframe-kitty.conf` on the **last** line, so it wins over the colours already set there.
- [ ] Wallpaper: copy it to `~/Pictures/Wallpapers/Lockscreen/tauframe/coast-anime.png`, update the paths in `Theme.qml`, and set `WALLS=(Lockscreen/tauframe/coast-anime.png)` in the sync script.
- [ ] Once it works: add screenshots plus Needs, Layout and Restore sections here, and a row in the main README.
