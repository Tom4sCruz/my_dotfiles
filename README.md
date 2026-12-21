# My Dotfiles

Hyprland rices, one folder each. Every folder has the same layout and its own README with
what it needs and how to restore it.

| Rice | What it is |
|---|---|
| [`jadeframe/`](jadeframe) | **Current.** Black frame around the screen with popups sliding out of it, jade window borders, quickshell bar, lock screen, power menu and timer pill, plus the jadeframe Neovim colorscheme. |
| [`minimal-lime/`](minimal-lime) | Previous. A minimal quickshell bar and popups, lime window borders, with waybar / wofi / wlogout as fallbacks. Frozen. |

## Restore a rice
```sh
cd jadeframe        # or minimal-lime
# then follow the "Restore" section of that folder's README
```

## Syncing
`configs-to-git` (`jadeframe/Home-src/Configs_Executables/configs_to_git.sh`) copies the live
files into `jadeframe/` and asks before committing and pushing. `minimal-lime/` is never touched.

The tag `rice-v1` is the repo before the split, with minimal-lime's files at the root.
