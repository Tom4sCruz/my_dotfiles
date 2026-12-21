#!/usr/bin/env bash
set -euo pipefail

REPO=~/src/Personal/my_dotfiles
cd "$REPO"

# mirror SRC DEST: make DEST an exact copy of SRC (removes files deleted from SRC)
mirror() {
  local src=$1 dest=$2
  rm -rf "$dest"
  mkdir -p "$(dirname "$dest")"
  cp -a "$src" "$dest"
}

# ~/.config directories
for dir in hypr kitty waybar wlogout wofi dunst quickshell \
  gtk-3.0 gtk-4.0 nwg-look xsettingsd qt5ct qt6ct \
  systemd/user; do
  mirror ~/.config/"$dir" ./.config/"$dir"
done

# Files in $HOME
mkdir -p ./Home
cp -a ~/.gtkrc-2.0 ./Home/

# GTK/GNOME interface settings (restore with: dconf load /org/gnome/desktop/interface/ < dconf-interface.ini)
dconf dump /org/gnome/desktop/interface/ >./dconf-interface.ini

# ~/.local/bin symlinks used by the rice (keybinds etc.)
rm -rf ./Home-local-bin && mkdir -p ./Home-local-bin
for link in configs-to-git lock screenshot-all screenshot-area; do
  cp -a ~/.local/bin/"$link" ./Home-local-bin/
done

# ~/src config-related executables
mirror ~/src/Personal/Configs_Executables ./Home-src/Configs_Executables

# Wallpapers
mirror ~/Pictures/Wallpapers ./Wallpapers

git status

read -p $'\e[1mDo you wish to commit-and-push? [y/N]\e[0m ' yn
case $yn in
[Yy]*)
  git add -A
  git commit -m "Auto-sync $(date '+%Y-%m-%d %H:%M:%S')"
  git push
  echo "✅ Dotfiles synced!"
  ;;
*)
  echo "❌ No commit was done."
  exit 0
  ;;
esac
