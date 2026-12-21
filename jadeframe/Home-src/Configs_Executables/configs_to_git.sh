#!/usr/bin/env bash
set -euo pipefail

# Syncs the live rice into its folder in the dotfiles repo, then offers to commit and push.
# Older rices live in sibling folders (e.g. minimal-lime/) and are never touched.
REPO=~/src/Personal/my_dotfiles
RICE=jadeframe
cd "$REPO"
mkdir -p "./$RICE"

# mirror SRC DEST: make DEST an exact copy of SRC (removes files deleted from SRC)
mirror() {
  local src=$1 dest=$2
  rm -rf "$dest"
  mkdir -p "$(dirname "$dest")"
  cp -a "$src" "$dest"
}

# ~/.config directories
for dir in hypr quickshell kitty nvim yazi \
  gtk-3.0 gtk-4.0 nwg-look xsettingsd qt5ct qt6ct \
  systemd/user; do
  mirror ~/.config/"$dir" "./$RICE/.config/$dir"
done

# Files in $HOME
mkdir -p "./$RICE/Home"
cp -a ~/.gtkrc-2.0 "./$RICE/Home/"

# GTK/GNOME interface settings (restore with: dconf load /org/gnome/desktop/interface/ < dconf-interface.ini)
dconf dump /org/gnome/desktop/interface/ >"./$RICE/dconf-interface.ini"

# ~/.local/bin symlinks used by the rice (keybinds etc.)
rm -rf "./$RICE/Home-local-bin" && mkdir -p "./$RICE/Home-local-bin"
for link in configs-to-git lock screenshot-all screenshot-area; do
  cp -a ~/.local/bin/"$link" "./$RICE/Home-local-bin/"
done

# ~/src config-related executables
mirror ~/src/Personal/Configs_Executables "./$RICE/Home-src/Configs_Executables"

# Wallpapers: only the ones the rice uses (see quickshell/Theme.qml), plus their credits.
# The rest of ~/Pictures/Wallpapers is other artists' work and stays out of this public repo.
WALLS=(Lockscreen/oil/31.png Lockscreen/scifi/36.png)
rm -rf "./$RICE/Wallpapers"
for w in "${WALLS[@]}"; do
  mkdir -p "./$RICE/Wallpapers/$(dirname "$w")"
  cp -a ~/Pictures/Wallpapers/"$w" "./$RICE/Wallpapers/$w"
done
# SOURCES.txt lines for the copied files only (a line starts with the file's number, e.g. "31<TAB>")
{
  grep -vE '^[0-9]+[[:space:].:]' ~/Pictures/Wallpapers/Lockscreen/SOURCES.txt | grep -v '^\s*$' | head -n 5 || true
  for w in "${WALLS[@]}"; do
    n=$(basename "$w" .png)
    grep -E "^$n[[:space:].:]" ~/Pictures/Wallpapers/Lockscreen/SOURCES.txt || true
  done
} >"./$RICE/Wallpapers/Lockscreen/SOURCES.txt"

git status

read -p $'\e[1mDo you wish to commit-and-push? [y/N]\e[0m ' yn
case $yn in
[Yy]*)
  git add -A
  git commit -m "Auto-sync $RICE $(date '+%Y-%m-%d %H:%M:%S')"
  git push
  echo "✅ Dotfiles synced!"
  ;;
*)
  echo "❌ No commit was done."
  exit 0
  ;;
esac
