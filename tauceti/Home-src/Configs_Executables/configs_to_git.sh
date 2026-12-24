#!/usr/bin/env bash
set -euo pipefail

# Saves what the current rice keeps outside its links, then offers to commit and push the repo.
# ~/.config/<dir> and ~/.gtkrc-2.0 are links into the rice's folder (see bin/rice), so edits to them
# are already in the repo. NEVER mirror a linked path: its source and destination are the same files.
REPO=~/src/Personal/my_dotfiles
RICE=$("$REPO/bin/rice" current) # stops here if no rice is linked
cd "$REPO"

# mirror SRC DEST: make DEST an exact copy of SRC (removes files deleted from SRC)
mirror() {
  local src=$1 dest=$2
  if [[ $(realpath -m "$src") == "$(realpath -m "$dest")" ]]; then
    echo "mirror: $src is already $dest" >&2
    return 1
  fi
  rm -rf "$dest"
  mkdir -p "$(dirname "$dest")"
  cp -a "$src" "$dest"
}

# Not linked, because systemd writes here itself
mirror ~/.config/systemd/user "./$RICE/.config/systemd/user"

# GTK/GNOME interface settings (restore with: dconf load /org/gnome/desktop/interface/ < dconf-interface.ini)
dconf dump /org/gnome/desktop/interface/ >"./$RICE/dconf-interface.ini"

# ~/.local/bin symlinks used by the rice (keybinds etc.)
rm -rf "./$RICE/Home-local-bin" && mkdir -p "./$RICE/Home-local-bin"
for link in configs-to-git lock rice screenshot-all screenshot-area; do
  cp -a ~/.local/bin/"$link" "./$RICE/Home-local-bin/"
done

# ~/src config-related executables
mirror ~/src/Personal/Configs_Executables "./$RICE/Home-src/Configs_Executables"

# Wallpapers: only the ones named in the rice's quickshell/Theme.qml, plus their credits.
# The rest of ~/Pictures/Wallpapers is other artists' work and stays out of this public repo.
# A rice that names none keeps its Wallpapers/ as it is.
mapfile -t WALLS < <(grep -oP '/Pictures/Wallpapers/\K[^"]+' "./$RICE/.config/quickshell/Theme.qml" | sort -u)
if ((${#WALLS[@]})); then
  for w in "${WALLS[@]}"; do # check first, so a wrong path cannot empty the folder
    [[ -f ~/Pictures/Wallpapers/$w ]] || { echo "Missing wallpaper: ~/Pictures/Wallpapers/$w" >&2; exit 1; }
  done
  rm -rf "./$RICE/Wallpapers"
  mkdir -p "./$RICE/Wallpapers/Lockscreen"
  for w in "${WALLS[@]}"; do
    mkdir -p "./$RICE/Wallpapers/$(dirname "$w")"
    cp -a ~/Pictures/Wallpapers/"$w" "./$RICE/Wallpapers/$w"
  done
  # SOURCES.txt lines for the copied files only (a line starts with the file's number, e.g. "31<TAB>")
  {
    grep -vE '^[0-9]+[[:space:].:]' ~/Pictures/Wallpapers/Lockscreen/SOURCES.txt | grep -v '^\s*$' | head -n 5 || true
    for w in "${WALLS[@]}"; do
      n=$(basename "${w%.*}")
      grep -E "^$n[[:space:].:]" ~/Pictures/Wallpapers/Lockscreen/SOURCES.txt || true
    done
  } >"./$RICE/Wallpapers/Lockscreen/SOURCES.txt"
fi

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
