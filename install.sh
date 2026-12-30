#!/usr/bin/env bash
# lainymedo installer — copy the Lain desktop overlay into the current $HOME.
#
# Usage: ./install.sh [--dry-run] [--no-services] [--with-tts]
#
# Existing files are backed up to ~/.lainymedo-backup-<timestamp>/ before
# overwriting. System paths (SDDM theme, GRUB) are NOT touched; see the final
# notes and README.
set -euo pipefail

REPO="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
DRY=0
SERVICES=1
WITH_TTS=0

usage() {
  cat <<'EOF'
lainymedo installer

Usage:
  ./install.sh [options]

Options:
  -n, --dry-run       Show what would be copied/changed, touch nothing
      --no-services   Do not run systemctl --user / fc-cache
      --with-tts      Also install piper TTS runtime + amy model (~330 MB)
  -h, --help          Show this help

Installs into:
  ~/.local/bin, ~/.local/share/lain-themes, ~/.local/share/serpantinum,
  ~/.local/share/fonts/lain, ~/.local/share/wayland-sessions,
  ~/.config/*, ~/.dmrc
Requires a base Serpantinum installation at ~/.local/share/serpantinum.
EOF
}

while [ $# -gt 0 ]; do
  case "$1" in
    -n|--dry-run) DRY=1 ;;
    --no-services) SERVICES=0 ;;
    --with-tts) WITH_TTS=1 ;;
    -h|--help) usage; exit 0 ;;
    *) echo "unknown option: $1" >&2; usage >&2; exit 2 ;;
  esac
  shift
done

[ -d "$REPO/share/lain-themes" ] && [ -d "$REPO/scripts" ] || {
  echo "error: run install.sh from the lainymedo repo root" >&2; exit 1
}

STAMP="$(date +%Y%m%d-%H%M%S)"
BACKUP="$HOME/.lainymedo-backup-$STAMP"

backup() {
  local target="$1"
  [ -e "$target" ] || [ -L "$target" ] || return 0
  local rel="${target#"$HOME"/}"
  if [ "$DRY" = 1 ]; then
    echo "  backup  $target"
    return 0
  fi
  mkdir -p "$BACKUP/$(dirname "$rel")"
  cp -a "$target" "$BACKUP/$rel"
}

ESC_HOME="${HOME//&/\\&}"
ESC_HOME="${ESC_HOME//|/\\|}"

rewrite_file() {
  local f="$1"
  case "$f" in
    *.png|*.jpg|*.jpeg|*.webp|*.wav|*.ttf|*.otf|*.onnx|*.pf2) return 0 ;;
  esac
  if grep -qI '/home/devilman' "$f" 2>/dev/null; then
    sed -i "s|/home/devilman|$ESC_HOME|g" "$f"
  fi
}

same_file() {
  local src="$1" dest="$2"
  if grep -qI '/home/devilman' "$src" 2>/dev/null; then
    sed "s|/home/devilman|$ESC_HOME|g" "$src" | cmp -s - "$dest" 2>/dev/null
  else
    cmp -s "$src" "$dest" 2>/dev/null
  fi
}

install_file() {
  local src="$1" dest="$2"
  if [ -e "$dest" ] || [ -L "$dest" ]; then
    if same_file "$src" "$dest"; then
      [ "$DRY" = 0 ] && [ -f "$dest" ] && rewrite_file "$dest"
      return 0
    fi
    backup "$dest"
  fi
  if [ "$DRY" = 1 ]; then
    echo "  copy    $dest"
  else
    mkdir -p "$(dirname "$dest")"
    cp -a "$src" "$dest"
    [ -f "$dest" ] && rewrite_file "$dest"
  fi
}

install_tree() {
  local src="$1" dest="$2" f rel target
  while IFS= read -r -d '' f; do
    rel="${f#"$src"/}"
    target="$dest/$rel"
    install_file "$f" "$target"
  done < <(find "$src" -type f -print0)
}

echo "LAINYMEDO INSTALLER // target: $HOME$([ "$DRY" = 1 ] && echo '  (DRY RUN)')"
echo

# ---------------------------------------------------------------- share files
echo "[1/4] share: themes, shell overlay, fonts, session"
install_tree "$REPO/share/lain-themes" "$HOME/.local/share/lain-themes"
if [ -d "$HOME/.local/share/serpantinum" ]; then
  install_tree "$REPO/share/serpantinum" "$HOME/.local/share/serpantinum"
else
  echo "  note: ~/.local/share/serpantinum not found — copying full overlay anyway"
  echo "        (install the base Serpantinum shell afterwards if needed)"
  install_tree "$REPO/share/serpantinum" "$HOME/.local/share/serpantinum"
fi
install_tree "$REPO/share/fonts/lain" "$HOME/.local/share/fonts/lain"
install_tree "$REPO/share/wayland-sessions" "$HOME/.local/share/wayland-sessions"

# -------------------------------------------------------------------- scripts
echo "[2/4] scripts -> ~/.local/bin"
install_tree "$REPO/scripts" "$HOME/.local/bin"
if [ "$DRY" = 0 ]; then
  for f in "$REPO"/scripts/*; do
    chmod +x "$HOME/.local/bin/$(basename "$f")" 2>/dev/null || true
  done
fi
for link in serpantinum serpantinumd; do
  target="$HOME/.local/bin/$link"
  src="$HOME/.local/share/serpantinum/bin/$link"
  if [ -L "$target" ] && [ "$(readlink "$target")" = "$src" ]; then
    continue
  fi
  if [ -e "$target" ] || [ -L "$target" ]; then
    backup "$target"
  fi
  if [ "$DRY" = 1 ]; then
    echo "  symlink $target -> $src"
  else
    ln -sfn "$src" "$target"
  fi
done

# --------------------------------------------------------------------- config
echo "[3/4] config -> ~/.config (and ~/.dmrc)"
for entry in "$REPO"/config/*; do
  name="$(basename "$entry")"
  if [ "$name" = "dmrc" ]; then
    install_file "$entry" "$HOME/.dmrc"
  elif [ -d "$entry" ]; then
    install_tree "$entry" "$HOME/.config/$name"
  else
    install_file "$entry" "$HOME/.config/$name"
  fi
done

# -------------------------------------------------------------------- finish
echo "[4/4] services + checks"
if [ "$SERVICES" = 1 ] && [ "$DRY" = 0 ]; then
  command -v fc-cache >/dev/null 2>&1 && fc-cache -f >/dev/null 2>&1 || true
  if command -v systemctl >/dev/null 2>&1; then
    systemctl --user daemon-reload >/dev/null 2>&1 || true
    systemctl --user enable lain-wallpaper-rotate.timer >/dev/null 2>&1 || true
    systemctl --user enable lain-ambient.service >/dev/null 2>&1 || true
    systemctl --user start lain-wallpaper-rotate.timer >/dev/null 2>&1 || true
  fi
fi
if [ "$WITH_TTS" = 1 ]; then
  if [ "$DRY" = 1 ]; then
    echo "  + run scripts/lain-voice-tts-install (--with-tts)"
  else
    bash "$HOME/.local/bin/lain-voice-tts-install"
  fi
else
  echo "  TTS not installed — run: lain-voice-tts-install (or ./install.sh --with-tts)"
fi
if [ "$DRY" = 0 ] && command -v niri >/dev/null 2>&1 && [ -f "$HOME/.config/niri/config.kdl" ]; then
  if niri validate -c "$HOME/.config/niri/config.kdl" >/dev/null 2>&1; then
    echo "  niri config: valid"
  else
    echo "  niri config: INVALID — run: niri validate -c ~/.config/niri/config.kdl"
  fi
fi
if [ -d "$BACKUP" ]; then
  echo "  backup: $BACKUP"
fi

cat <<'EOF'

Manual steps after install:
  1. Log out and choose the Niri / Lainymedo session at the display manager.
  2. SDDM theme (needs sudo):
       sudo cp ~/.local/share/lain-themes/layer-12/sddm-Main.qml \
         /usr/share/sddm/themes/ii-pixel/Main.qml
     (lain-theme switch <layer> updates the copy for the active layer)
  3. GRUB theme (needs sudo):  lain-grub-install
  4. Brave theme: brave://extensions -> Developer mode -> Load unpacked ->
       ~/.local/share/lain-themes/brave-theme-current
  5. Obsidian: copy ~/.config/obsidian/lain-theme.css to
       <vault>/.obsidian/snippets/lain-theme.css and enable it in Appearance.
  6. Optional ambient OST files go in: ~/.local/share/music/lain/
     (see docs/music-tracks.txt)
  7. Run the self-check:  lain-doctor   (or: lain-theme doctor)
EOF
