#!/usr/bin/env bash
# lainymedo installer — copy the Lain desktop overlay into the current $HOME.
#
# Usage: ./install.sh [options]
#
# Existing files are backed up to ~/.lainymedo-backup-<timestamp>/ before
# overwriting. Every file/directory added or replaced is recorded in
# ~/.local/state/lainymedo/ so `./install.sh --uninstall` can restore the
# previous state (files that already existed and were identical are left alone
# and not recorded).
#
# System paths (SDDM theme, GRUB) are NOT touched; see the final notes. Use
# `lain-sddm-install`, `lain-grub-install` (both with --dry-run/--uninstall)
# for those explicit privileged steps.
set -euo pipefail

REPO="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ORIG_ARGS=("$@")
DRY=0
SERVICES=1
WITH_TTS=0
WITH_AMBIENT=0
WITH_WALLPAPER_ROTATION=0
PLAIN=0
MUTE=0
DEPS=0
KITTY=0
NO_KITTY=0
YES=0
FORCE=0
UNINSTALL=0
PURGE=0

# Selection ----------------------------------------------------------------
ONLY_SET=0
DO_THEMES=1
DO_SHELL=1
DO_FONTS=1
DO_SESSION=1
DO_SCRIPTS=1
DO_CONFIG=1
ONLY_CONFIGS=()
SKIP_CONFIGS=()
CONFIGS_MODE=""      # "" (auto) | ask | all | none

# Prerequisites ------------------------------------------------------------
# Core commands needed by the overlay/scripts themselves (hard preflight).
HARD_CMDS=(python3 jq ffmpeg)
# Recommended commands used by the desktop scripts / keybinds. Missing ones
# are reported with the --deps hint but do not block the install.
OPTIONAL_CMDS=(quickshell niri fc-cache pw-play matugen mpv playerctl wl-paste cliphist magick socat rofi notify-send grim wtype kitty firefox nautilus)

usage() {
  cat <<'EOF'
lainymedo installer // NAVI OS overlay

Usage:
  ./install.sh [options]
  ./install.sh --uninstall [--dry-run] [--purge]

Options:
  -n, --dry-run       Show what would be copied/changed, touch nothing
      --no-services   Do not run systemctl --user / fc-cache
      --with-tts      Also install Piper TTS runtime + amy model (~330 MB)
      --with-ambient  Enable + start lain-ambient.service (needs music in ~/.local/share/music/lain/)
      --with-wallpaper-rotation  Enable + start lain-wallpaper-rotate.timer (15 min rotation)
      --deps          Install distro packages first (via install-deps.sh --yes)
      --plain         Plain ASCII output: no colors, boxes, animation, sounds
      --mute          Keep the Lain TUI but disable sound cues
      --kitty         Relaunch inside kitty with Departure Mono / Pixelify colors
      --no-kitty      Never offer the kitty relaunch
  -y, --yes           Non-interactive: install all selected groups without asking
      --force         Continue even if required commands are missing
      --only=GROUPS   Comma list: share | scripts | config | all, share sub-items
                      (themes,shell,fonts,session), or config names
                      (niri,kitty,fish,serpantinum,...). Example:
                      --only=niri,kitty  or  --only=share,scripts
      --skip-configs=LIST  Comma list of config entries to leave untouched
      --configs=MODE  ask (ask before replacing existing config files, default
                      on a TTY), all (replace with backup), none (skip configs)
      --uninstall     Restore backups and remove files added by install.sh
      --purge         With --uninstall: also delete lainymedo runtime state
                      (~/.local/state/lainymedo, its lain-* files in
                      ~/.local/state/serpantinum) and ~/.lainymedo-backup-*
  -h, --help          Show this help

Installs into:
  ~/.local/bin, ~/.local/share/lain-themes, ~/.local/share/serpantinum,
  ~/.local/share/fonts/lain, ~/.local/share/wayland-sessions,
  ~/.config/* (selected/confirmed), ~/.dmrc
Requires an existing base Serpantinum installation (or its overlay copy) at
~/.local/share/serpantinum; see share/serpantinum/UPSTREAM.md.

Other steps (explicit, sudo):
  lain-sddm-install [--layer layer-NN] [--dry-run] [--uninstall]
  lain-grub-install [--dry-run] [--uninstall]
EOF
}

while [ $# -gt 0 ]; do
  case "$1" in
    -n|--dry-run) DRY=1 ;;
    --no-services) SERVICES=0 ;;
    --with-tts) WITH_TTS=1 ;;
    --with-ambient) WITH_AMBIENT=1 ;;
    --with-wallpaper-rotation) WITH_WALLPAPER_ROTATION=1 ;;
    --deps) DEPS=1 ;;
    --plain) PLAIN=1 ;;
    --mute) MUTE=1 ;;
    --kitty) KITTY=1 ;;
    --no-kitty) NO_KITTY=1 ;;
    -y|--yes) YES=1 ;;
    --force) FORCE=1 ;;
    --uninstall) UNINSTALL=1 ;;
    --purge) PURGE=1 ;;
    --only) [ $# -ge 2 ] || { echo "--only needs a value" >&2; exit 2; }; ONLY_SET=1; ONLY_RAW="$2"; shift ;;
    --only=*) ONLY_SET=1; ONLY_RAW="${1#--only=}" ;;
    --skip-configs) [ $# -ge 2 ] || { echo "--skip-configs needs a value" >&2; exit 2; }; SKIP_RAW="$2"; shift ;;
    --skip-configs=*) SKIP_RAW="${1#--skip-configs=}" ;;
    --configs) [ $# -ge 2 ] || { echo "--configs needs a value" >&2; exit 2; }; CONFIGS_MODE="$2"; shift ;;
    --configs=*) CONFIGS_MODE="${1#--configs=}" ;;
    -h|--help) usage; exit 0 ;;
    *) echo "unknown option: $1" >&2; usage >&2; exit 2 ;;
  esac
  shift
done

if [ "$PURGE" = 1 ] && [ "$UNINSTALL" != 1 ]; then
  echo "--purge is only valid together with --uninstall" >&2
  exit 2
fi

case "${CONFIGS_MODE:-}" in
  ""|ask|all|none) ;;
  *) echo "invalid --configs value: $CONFIGS_MODE (use ask|all|none)" >&2; exit 2 ;;
esac

[ -d "$REPO/share/lain-themes" ] && [ -d "$REPO/scripts" ] || {
  echo "error: run install.sh from the lainymedo repo root" >&2; exit 1
}

# ------------------------------------------------------------------ TUI init
export LAIN_REPO="$REPO"
[ "$PLAIN" = 1 ] && export LAIN_TUI_PLAIN=1
[ "$MUTE" = 1 ] && export LAIN_TUI_MUTE=1
[ "$KITTY" = 1 ] && export LAIN_TUI_KITTY=1
[ "$NO_KITTY" = 1 ] && export LAIN_NO_KITTY=1
[ "$DRY" = 1 ] && export LAIN_TUI_FAST=1

# shellcheck source=scripts/lain-tui.sh
. "$REPO/scripts/lain-tui.sh"
tui_color_init
tui_glyphs
tui_sound_init

# Optional rich terminal: relaunch inside kitty with the Lain pixel fonts.
if [ "$PLAIN" = 0 ] && [ -z "${LAIN_TUI_IN_KITTY:-}" ] && [ -z "${LAIN_NO_KITTY:-}" ]; then
  tui_maybe_kitty "$REPO/install.sh" "${ORIG_ARGS[@]}"
fi
tui_kitty_osc

STAMP="$(date +%Y%m%d-%H%M%S)"
BACKUP="$HOME/.lainymedo-backup-$STAMP"
MANIFEST_DIR="$HOME/.local/state/lainymedo"
MANIFEST="$MANIFEST_DIR/install-manifest.tsv"
MANIFEST_DIRS="$MANIFEST_DIR/install-dirs.txt"

N_CHANGED=0
N_SAME=0
N_BACKED=0
N_SKIPPED=0
NIRI_STATUS="not checked"

declare -A MAN_KIND=() MAN_VAL=() DIR_SEEN=()
if [ -f "$MANIFEST" ]; then
  while IFS=$'\t' read -r m_rel m_kind m_val; do
    [ -n "${m_rel:-}" ] || continue
    MAN_KIND["$m_rel"]="$m_kind"
    MAN_VAL["$m_rel"]="${m_val:-}"
  done < "$MANIFEST"
fi
if [ -f "$MANIFEST_DIRS" ]; then
  while IFS= read -r m_dir; do
    [ -n "$m_dir" ] && DIR_SEEN["$m_dir"]=1
  done < "$MANIFEST_DIRS"
fi

# --------------------------------------------------------------- helpers ----
manifest_add() {
  # manifest_add <rel> <kind> <value>
  local rel="$1" kind="$2" val="${3:-}"
  [ -n "${MAN_KIND[$rel]+x}" ] && return 0
  MAN_KIND["$rel"]="$kind"
  MAN_VAL["$rel"]="$val"
  if [ "$DRY" = 0 ]; then
    mkdir -p "$MANIFEST_DIR"
    printf '%s\t%s\t%s\n' "$rel" "$kind" "$val" >> "$MANIFEST"
  fi
}

record_dir() {
  local rel="$1"
  [ -n "${DIR_SEEN[$rel]+x}" ] && return 0
  DIR_SEEN["$rel"]=1
  if [ "$DRY" = 0 ]; then
    mkdir -p "$MANIFEST_DIR"
    printf '%s\n' "$rel" >> "$MANIFEST_DIRS"
  fi
}

ensure_parent() {
  # Create missing parent dirs one level at a time, recording every new dir.
  local dir="$1" missing=() d rel
  while [ ! -d "$dir" ]; do
    missing=("$dir" "${missing[@]}")
    dir="$(dirname "$dir")"
  done
  for d in "${missing[@]}"; do
    record_dir "${d#"$HOME"/}"
    [ "$DRY" = 0 ] && mkdir -p "$d"
  done
}

backup() {
  local target="$1"
  [ -e "$target" ] || [ -L "$target" ] || return 0
  local rel="${target#"$HOME"/}"
  N_BACKED=$((N_BACKED + 1))
  if [ "$DRY" = 1 ]; then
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
    *.png|*.jpg|*.jpeg|*.webp|*.wav|*.ttf|*.otf|*.ttc|*.onnx|*.pf2|*.qsb|*.gif) return 0 ;;
    *.mp3|*.ogg|*.flac) return 0 ;;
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
  local rel="${dest#"$HOME"/}"
  if [ -e "$dest" ] || [ -L "$dest" ]; then
    if same_file "$src" "$dest"; then
      N_SAME=$((N_SAME + 1))
      [ "$DRY" = 0 ] && [ -f "$dest" ] && rewrite_file "$dest"
      return 0
    fi
    backup "$dest"
    if [ -z "${MAN_KIND[$rel]+x}" ]; then
      manifest_add "$rel" replace "${BACKUP#"$HOME"/}/$rel"
    fi
  else
    manifest_add "$rel" created ""
  fi
  N_CHANGED=$((N_CHANGED + 1))
  if [ "$DRY" = 1 ]; then
    return 0
  fi
  ensure_parent "$(dirname "$dest")"
  cp -a "$src" "$dest"
  [ -f "$dest" ] && rewrite_file "$dest"
  return 0
}

install_tree() {
  local src="$1" dest="$2" f rel target
  while IFS= read -r -d '' f; do
    rel="${f#"$src"/}"
    target="$dest/$rel"
    install_file "$f" "$target"
  done < <(find "$src" -type f ! -path '*/__pycache__/*' ! -name '*.pyc' -print0)
}

ask_yes() {
  # ask_yes "question" [default: y|n] -> returns 0 for yes
  local prompt="$1" def="${2:-y}" ans=""
  printf '  %s [%s] ' "$prompt" "$([ "$def" = n ] && echo 'y/N' || echo 'Y/n')"
  IFS= read -r ans || ans=""
  [ -z "$ans" ] && ans="$def"
  case "$ans" in y|Y|yes|YES) return 0 ;; *) return 1 ;; esac
}

list_has() {
  local needle="$1"; shift
  local x
  for x in "$@"; do [ "$x" = "$needle" ] && return 0; done
  return 1
}

# ----------------------------------------------------------------- uninstall -
if [ "$UNINSTALL" = 1 ]; then
  tui_banner "lainymedo // uninstall"
  if [ ! -f "$MANIFEST" ] && [ ! -f "$MANIFEST_DIRS" ]; then
    tui_info "no install manifest found at $MANIFEST — nothing to restore"
    tui_note "if you installed an older version, restore ~/.lainymedo-backup-* manually"
    exit 0
  fi
  n_restored=0 n_removed=0 n_missing=0
  if [ -f "$MANIFEST" ]; then
    while IFS=$'\t' read -r u_rel u_kind u_val; do
      [ -n "${u_rel:-}" ] || continue
      target="$HOME/$u_rel"
      if [ "$u_kind" = "replace" ] && [ -n "${u_val:-}" ]; then
        bpath="$HOME/$u_val"
        if [ -e "$bpath" ] || [ -L "$bpath" ]; then
          if [ "$DRY" = 1 ]; then
            tui_info "[dry-run] restore $u_rel <- $u_val"
          else
            rm -f "$target" 2>/dev/null || true
            mkdir -p "$(dirname "$target")"
            cp -a "$bpath" "$target"
          fi
          n_restored=$((n_restored + 1))
        else
          tui_warn "original backup missing for $u_rel ($u_val) — leaving current file"
          n_missing=$((n_missing + 1))
        fi
      elif [ "$u_kind" = "created" ]; then
        if [ -e "$target" ] || [ -L "$target" ]; then
          if [ "$DRY" = 1 ]; then
            :
          else
            rm -f "$target"
          fi
          n_removed=$((n_removed + 1))
        fi
      fi
    done < "$MANIFEST"
  fi
  if [ -f "$MANIFEST_DIRS" ]; then
    # deepest first so nested newly-created dirs disappear cleanly
    while IFS= read -r u_dir; do
      [ -n "$u_dir" ] || continue
      [ "$DRY" = 1 ] && continue
      rmdir "$HOME/$u_dir" 2>/dev/null || true
    done < <(sort -r -u "$MANIFEST_DIRS")
  fi
  # ~/.config/cava/config is generated by matugen on the first layer switch;
  # remove it on uninstall only when it did not exist before that switch.
  if [ -f "$MANIFEST_DIR/matugen-created-cava" ]; then
    if [ "$DRY" = 0 ]; then
      rm -rf "$HOME/.config/cava"
      rm -f "$MANIFEST_DIR/matugen-created-cava"
    else
      tui_info "[dry-run] remove generated ~/.config/cava"
    fi
  fi
  if [ "$DRY" = 0 ]; then
    rm -f "$MANIFEST" "$MANIFEST_DIRS"
    if command -v systemctl >/dev/null 2>&1; then
      systemctl --user disable --now lain-wallpaper-rotate.timer >/dev/null 2>&1 || true
      systemctl --user disable --now lain-ambient.service >/dev/null 2>&1 || true
      systemctl --user disable --now lain-night-watch.timer >/dev/null 2>&1 || true
      systemctl --user daemon-reload >/dev/null 2>&1 || true
    fi
  fi
  if [ "$PURGE" = 1 ]; then
    if [ "$DRY" = 1 ]; then
      tui_info "[dry-run] would delete ~/.local/state/lainymedo, ~/.local/state/serpantinum/lain-* and ~/.lainymedo-backup-*"
    else
      rm -rf "$HOME/.local/state/lainymedo"
      rm -f "$HOME/.local/state/serpantinum/lain-layer" "$HOME/.local/state/serpantinum/lain-splash.json" \
            "$HOME/.local/state/serpantinum/lain-greeting" "$HOME/.local/state/serpantinum/lain-wallpaper-index.txt"
      for bdir in "$HOME"/.lainymedo-backup-*; do
        [ -e "$bdir" ] && rm -rf "$bdir"
      done
    fi
  fi
  tui_box_open "UNINSTALL $([ "$DRY" = 1 ] && echo 'DRY RUN' || echo 'COMPLETE')"
  tui_box_line "restored $n_restored · removed $n_removed · missing backups $n_missing" "$C_TEXT"
  if [ "$PURGE" = 1 ]; then
    tui_box_wrap "State and backups were purged (--purge)." "$C_SUB"
  else
    tui_box_wrap "Backups/state were kept under ~/.lainymedo-backup-* and ~/.local/state/lainymedo for safety (use --uninstall --purge to remove them)." "$C_SUB"
  fi
  tui_box_close
  exit 0
fi

# --------------------------------------------------------------- preflight ---
preflight() {
  local missing_hard=() missing_opt=() c
  local has_magick=0
  for c in "${HARD_CMDS[@]}"; do
    command -v "$c" >/dev/null 2>&1 || missing_hard+=("$c")
  done
  for c in "${OPTIONAL_CMDS[@]}"; do
    if [ "$c" = "magick" ]; then
      if command -v magick >/dev/null 2>&1 || command -v convert >/dev/null 2>&1; then
        has_magick=1; continue
      fi
    fi
    command -v "$c" >/dev/null 2>&1 || missing_opt+=("$c")
  done
  if [ "${#missing_opt[@]}" -gt 0 ]; then
    tui_warn "optional tools not found: ${missing_opt[*]}"
    tui_note "some features (matugen colors, ambient music, media keys, clipboard, TTS) need them — run: ./install.sh --deps"
  fi
  if [ "${#missing_hard[@]}" -gt 0 ]; then
    tui_err "required commands missing: ${missing_hard[*]}"
    tui_note "install them with ./install.sh --deps (or your package manager), then rerun"
    if [ "$FORCE" = 1 ]; then
      tui_warn "--force given — continuing without: ${missing_hard[*]}"
    else
      exit 1
    fi
  fi
}

# --------------------------------------------------------------------- header
tui_banner "present day, present time. // overlay installer"
tui_item "target" "$HOME$([ "$DRY" = 1 ] && echo '  ::  DRY RUN')" "$C_CREAM"
tui_item "repo" "$REPO" "$C_SUB"
if [ "$PLAIN" = 0 ]; then tui_sound startup 0.45; fi

# ------------------------------------------------------------------ distro deps
if [ "$DEPS" = 1 ]; then
  tui_stage "0/4" "SYSTEM DEPS" "install-deps.sh --yes"
  deps_args=(--deps-only --yes)
  [ "$DRY" = 1 ] && deps_args+=(--dry-run)
  [ "$PLAIN" = 1 ] && deps_args+=(--plain)
  [ "$MUTE" = 1 ] && deps_args+=(--mute)
  if [ -f "$REPO/install-deps.sh" ]; then
    if ! bash "$REPO/install-deps.sh" "${deps_args[@]}"; then
      tui_err "distro package installation failed — install deps manually then rerun ./install.sh"
      exit 1
    fi
  else
    tui_warn "install-deps.sh not found in repo — skipping"
  fi
  tui_stage_end
fi

# ----------------------------------------------------------------- selection --
CONFIG_NAMES=()
for entry in "$REPO"/config/*; do
  CONFIG_NAMES+=("$(basename "$entry")")
done

if [ "$ONLY_SET" = 1 ]; then
  DO_THEMES=0; DO_SHELL=0; DO_FONTS=0; DO_SESSION=0; DO_SCRIPTS=0; DO_CONFIG=0
  IFS=',' read -r -a only_tokens <<< "$ONLY_RAW"
  for tok in "${only_tokens[@]}"; do
    tok="${tok// /}"
    [ -n "$tok" ] || continue
    case "$tok" in
      all) DO_THEMES=1; DO_SHELL=1; DO_FONTS=1; DO_SESSION=1; DO_SCRIPTS=1; DO_CONFIG=1 ;;
      share) DO_THEMES=1; DO_SHELL=1; DO_FONTS=1; DO_SESSION=1 ;;
      themes) DO_THEMES=1 ;;
      shell) DO_SHELL=1 ;;
      fonts) DO_FONTS=1 ;;
      session) DO_SESSION=1 ;;
      scripts|bin) DO_SCRIPTS=1 ;;
      config|configs) DO_CONFIG=1 ;;
      *)
        if [ -e "$REPO/config/$tok" ]; then
          DO_CONFIG=1
          ONLY_CONFIGS+=("$tok")
        else
          echo "error: unknown --only token: $tok" >&2
          exit 2
        fi ;;
    esac
  done
fi
if [ -n "${SKIP_RAW:-}" ]; then
  IFS=',' read -r -a skip_tokens <<< "$SKIP_RAW"
  for tok in "${skip_tokens[@]}"; do
    tok="${tok// /}"
    [ -n "$tok" ] && SKIP_CONFIGS+=("$tok")
  done
fi
if [ "$DO_CONFIG" = 1 ] && [ "$CONFIGS_MODE" = "none" ]; then
  DO_CONFIG=0
fi

INTERACTIVE=0
if [ "$DRY" = 0 ] && [ "$YES" = 0 ] && [ -t 0 ]; then INTERACTIVE=1; fi

if [ "$INTERACTIVE" = 1 ] && [ "$ONLY_SET" = 0 ]; then
  echo
  tui_info "Choose groups to install (each defaults to yes; existing files are backed up):"
  ask_yes "Install SHARE files (themes, Serpantinum overlay, fonts, wayland session)?" y || {
    DO_THEMES=0; DO_SHELL=0; DO_FONTS=0; DO_SESSION=0
  }
  ask_yes "Install SCRIPTS into ~/.local/bin?" y || DO_SCRIPTS=0
  ask_yes "Install CONFIG files into ~/.config and ~/.dmrc?" y || DO_CONFIG=0
fi

# Dependency preflight happens before any file under $HOME is touched.
if [ "$DRY" = 0 ] || [ "$DEPS" = 0 ]; then
  preflight
fi
if [ "$DRY" = 1 ]; then
  tui_info "dry-run: would check required commands (${HARD_CMDS[*]})"
fi

# ---------------------------------------------------------------- share files
if [ "$DO_THEMES" = 1 ] || [ "$DO_SHELL" = 1 ] || [ "$DO_FONTS" = 1 ] || [ "$DO_SESSION" = 1 ]; then
  tui_stage "1/4" "SHARE" "themes · shell overlay · fonts · session"
  if [ "$DO_THEMES" = 1 ]; then
    tui_item "themes" "~/.local/share/lain-themes" "$C_SUB"
    install_tree "$REPO/share/lain-themes" "$HOME/.local/share/lain-themes"
  fi
  if [ "$DO_SHELL" = 1 ]; then
    tui_item "shell" "~/.local/share/serpantinum" "$C_SUB"
    if [ ! -d "$HOME/.local/share/serpantinum/src/quickshell" ]; then
      tui_warn "base Serpantinum not found — this repo ships the overlay (including assets); copying it anyway"
      tui_note "for upstream updates see share/serpantinum/UPSTREAM.md"
    fi
    install_tree "$REPO/share/serpantinum" "$HOME/.local/share/serpantinum"
  fi
  if [ "$DO_FONTS" = 1 ]; then
    tui_item "fonts" "~/.local/share/fonts/lain" "$C_SUB"
    install_tree "$REPO/share/fonts/lain" "$HOME/.local/share/fonts/lain"
  fi
  if [ "$DO_SESSION" = 1 ]; then
    tui_item "session" "~/.local/share/wayland-sessions" "$C_SUB"
    install_tree "$REPO/share/wayland-sessions" "$HOME/.local/share/wayland-sessions"
  fi
  if [ "$DRY" = 1 ]; then
    tui_info "$N_CHANGED would change, $N_SAME unchanged"
  fi
  tui_stage_end
  if [ "$PLAIN" = 0 ]; then tui_sound click 0.25; fi
fi

# -------------------------------------------------------------------- scripts
if [ "$DO_SCRIPTS" = 1 ]; then
  tui_stage "2/4" "SCRIPTS" "lain-* commands + symlinks"
  tui_item "bin" "~/.local/bin" "$C_SUB"
  install_tree "$REPO/scripts" "$HOME/.local/bin"
  if [ "$DRY" = 0 ]; then
    for f in "$REPO"/scripts/*; do
      [ -f "$f" ] && chmod +x "$HOME/.local/bin/$(basename "$f")" 2>/dev/null || true
    done
  fi
  for link in serpantinum serpantinumd; do
    target="$HOME/.local/bin/$link"
    src="$HOME/.local/share/serpantinum/bin/$link"
    if [ -L "$target" ] && [ "$(readlink "$target")" = "$src" ]; then
      N_SAME=$((N_SAME + 1))
      continue
    fi
    rel_link="${target#"$HOME"/}"
    if [ -e "$target" ] || [ -L "$target" ]; then
      backup "$target"
      if [ -z "${MAN_KIND[$rel_link]+x}" ]; then
        manifest_add "$rel_link" replace "${BACKUP#"$HOME"/}/$rel_link"
      fi
    else
      manifest_add "$rel_link" created ""
    fi
    N_CHANGED=$((N_CHANGED + 1))
    if [ "$DRY" = 0 ]; then
      ensure_parent "$(dirname "$target")"
      ln -sfn "$src" "$target"
    fi
  done
  if [ "$DRY" = 1 ]; then
    tui_info "$N_CHANGED would change, $N_SAME unchanged (cumulative)"
  fi
  tui_stage_end
  if [ "$PLAIN" = 0 ]; then tui_sound click 0.25; fi
fi

# --------------------------------------------------------------------- config
if [ "$DO_CONFIG" = 1 ] && [ "${#CONFIG_NAMES[@]}" -gt 0 ]; then
  # Decide config mode: explicit --configs wins; otherwise auto -> ask on a
  # TTY, all for --yes / non-interactive / --only / --dry-run.
  if [ -z "$CONFIGS_MODE" ]; then
    if [ "$INTERACTIVE" = 1 ] && [ "$ONLY_SET" = 0 ]; then
      CONFIGS_MODE="ask"
    else
      CONFIGS_MODE="all"
    fi
  fi
  tui_stage "3/4" "CONFIG" "~/.config/* and ~/.dmrc · mode=$CONFIGS_MODE"
  for entry in "$REPO"/config/*; do
    name="$(basename "$entry")"
    if [ "${#ONLY_CONFIGS[@]}" -gt 0 ] && ! list_has "$name" "${ONLY_CONFIGS[@]}"; then
      N_SKIPPED=$((N_SKIPPED + 1))
      continue
    fi
    if [ "${#SKIP_CONFIGS[@]}" -gt 0 ] && list_has "$name" "${SKIP_CONFIGS[@]}"; then
      N_SKIPPED=$((N_SKIPPED + 1))
      continue
    fi

    dest_base="$HOME/.config/$name"
    [ "$name" = "dmrc" ] && dest_base="$HOME/.dmrc"

    # In ask mode, ask once per existing conflicting config entry (default no).
    if [ "$CONFIGS_MODE" = "ask" ]; then
      conflict=0
      if [ -d "$entry" ]; then
        while IFS= read -r -d '' cf; do
          relf="${cf#"$entry"/}"
          if [ -e "$dest_base/$relf" ] && ! same_file "$cf" "$dest_base/$relf"; then
            conflict=1; break
          fi
        done < <(find "$entry" -type f ! -path '*/__pycache__/*' ! -name '*.pyc' -print0)
      elif [ -e "$dest_base" ] && ! same_file "$entry" "$dest_base"; then
        conflict=1
      fi
      if [ "$conflict" = 1 ]; then
        if [ "$INTERACTIVE" = 1 ]; then
          if ! ask_yes "overwrite existing ~/.config/$name (backed up first)?" n; then
            N_SKIPPED=$((N_SKIPPED + 1))
            continue
          fi
        else
          tui_warn "config exists and differs, skipped (--configs=ask): $name"
          N_SKIPPED=$((N_SKIPPED + 1))
          continue
        fi
      fi
    fi

    # Pre-validate the shipped niri config when niri is available.
    if [ "$name" = "niri" ] && [ "$DRY" = 0 ] && command -v niri >/dev/null 2>&1; then
      if ! niri validate -c "$entry/config.kdl" >/dev/null 2>&1; then
        tui_warn "shipped niri config failed validation — skipping niri config"
        N_SKIPPED=$((N_SKIPPED + 1))
        continue
      fi
    fi

    if [ "$name" = "dmrc" ]; then
      install_file "$entry" "$HOME/.dmrc"
    elif [ -d "$entry" ]; then
      install_tree "$entry" "$dest_base"
    else
      install_file "$entry" "$dest_base"
    fi

    # Post-validate niri config; restore the backup if it somehow broke.
    if [ "$name" = "niri" ] && [ "$DRY" = 0 ] && command -v niri >/dev/null 2>&1; then
      if ! niri validate -c "$HOME/.config/niri/config.kdl" >/dev/null 2>&1; then
        if [ -f "$BACKUP/.config/niri/config.kdl" ]; then
          cp -a "$BACKUP/.config/niri/config.kdl" "$HOME/.config/niri/config.kdl"
          tui_warn "niri config invalid after install — restored your backup"
        else
          rm -f "$HOME/.config/niri/config.kdl"
          tui_warn "niri config invalid after install — removed new file"
        fi
      fi
    fi
  done
  [ "$N_SKIPPED" -gt 0 ] && tui_info "config entries skipped: $N_SKIPPED"
  if [ "$DRY" = 1 ]; then
    tui_info "$N_CHANGED would change, $N_SAME unchanged (cumulative)"
  fi
  tui_stage_end
  if [ "$PLAIN" = 0 ]; then tui_sound click 0.25; fi
fi

# -------------------------------------------------------------------- finish
tui_stage "4/4" "SERVICES" "font cache · systemd user (opt-in) · checks"
if [ "$SERVICES" = 1 ] && [ "$DRY" = 0 ]; then
  if [ "$DO_FONTS" = 1 ]; then
    if command -v fc-cache >/dev/null 2>&1; then
      tui_spin_run "rebuilding font cache" fc-cache -f || tui_warn "fc-cache failed — fonts may need a relogin"
    else
      tui_warn "fc-cache not found — install fontconfig"
    fi
  fi
  if command -v systemctl >/dev/null 2>&1; then
    tui_spin_run "systemd --user daemon-reload" systemctl --user daemon-reload || true
    if [ "$WITH_WALLPAPER_ROTATION" = 1 ]; then
      tui_spin_run "enable --now lain-wallpaper-rotate.timer" systemctl --user enable --now lain-wallpaper-rotate.timer || true
      tui_info "wallpaper rotation: every 15 min (disable: systemctl --user disable --now lain-wallpaper-rotate.timer)"
    else
      tui_info "wallpaper rotation: off (opt-in: ./install.sh --with-wallpaper-rotation)"
    fi
    if [ "$WITH_AMBIENT" = 1 ]; then
      if [ -d "$HOME/.local/share/music/lain" ]; then
        tui_spin_run "enable --now lain-ambient.service" systemctl --user enable --now lain-ambient.service || true
      else
        tui_warn "ambient music enabled but ~/.local/share/music/lain does not exist yet — add tracks then: systemctl --user restart lain-ambient.service"
      fi
    else
      tui_info "ambient music: off (opt-in: ./install.sh --with-ambient)"
    fi
  fi
else
  [ "$DRY" = 1 ] && tui_info "dry-run: would run fc-cache + systemd user setup (services opt-in: wallpaper rotation / ambient)"
  [ "$SERVICES" = 0 ] && tui_info "--no-services: skipping fc-cache / systemctl"
fi
if [ "$WITH_TTS" = 1 ]; then
  if [ "$DRY" = 1 ]; then
    tui_info "would run scripts/lain-voice-tts-install (--with-tts)"
  else
    tui_info "installing Piper TTS + amy voice (~330 MB) ..."
    if bash "$HOME/.local/bin/lain-voice-tts-install"; then
      tui_ok "Piper TTS installed"
    else
      tui_warn "Piper TTS install failed — rerun: lain-voice-tts-install"
    fi
  fi
else
  tui_info "TTS not installed — run: lain-voice-tts-install (or ./install.sh --with-tts)"
fi
if [ "$DRY" = 0 ] && command -v niri >/dev/null 2>&1 && [ -f "$HOME/.config/niri/config.kdl" ]; then
  if niri validate -c "$HOME/.config/niri/config.kdl" >/dev/null 2>&1; then
    tui_ok "niri config: valid"
    NIRI_STATUS="valid"
  else
    tui_warn "niri config: INVALID — run: niri validate -c ~/.config/niri/config.kdl"
    NIRI_STATUS="INVALID"
  fi
fi
tui_stage_end
if [ "$PLAIN" = 0 ]; then tui_sound notify 0.45; fi

# -------------------------------------------------------------------- summary
tui_box_open "LAINYMEDO // $([ "$DRY" = 1 ] && echo 'DRY RUN' || echo 'INSTALL COMPLETE')"
if [ "$DRY" = 1 ]; then
  tui_box_line "$N_CHANGED files would change · $N_SAME unchanged · $N_BACKED would be backed up" "$C_TEXT"
else
  tui_box_line "copied $N_CHANGED · unchanged $N_SAME · backed up $N_BACKED · skipped $N_SKIPPED" "$C_TEXT"
fi
tui_box_line "target: $HOME" "$C_SUB"
if [ -d "$BACKUP" ]; then
  tui_box_line "backup: $BACKUP" "$C_PINK"
fi
tui_box_line "niri config: $NIRI_STATUS" "$C_GREEN"
tui_box_close

if [ "$DRY" = 1 ]; then
  echo
  tui_info "dry run finished — nothing was written. Run ./install.sh to apply."
  exit 0
fi

tui_box_open "NEXT STEPS // MANUAL"
tui_box_wrap "1. Log out and choose the Niri / Lainymedo session at the display manager." "$C_TEXT"
tui_box_wrap "2. SDDM theme (own dir, sudo): lain-sddm-install   [--dry-run | --uninstall | --layer layer-NN]" "$C_TEXT"
tui_box_wrap "3. GRUB theme (backup + sudo): lain-grub-install   [--dry-run | --uninstall]" "$C_TEXT"
tui_box_wrap "4. Brave: brave://extensions -> Developer mode -> Load unpacked -> ~/.local/share/lain-themes/brave-theme-current" "$C_TEXT"
tui_box_wrap "5. Obsidian (opt-in): lain-theme switch layer-NN --with-obsidian" "$C_TEXT"
tui_box_wrap "6. Optional OST music goes in ~/.local/share/music/lain/ (see docs/music-tracks.txt); enable with --with-ambient" "$C_TEXT"
tui_box_wrap "7. Self-check: lain-doctor  (or lain-theme doctor)" "$C_GREEN"
tui_box_wrap "8. Undo overlay install: ./install.sh --uninstall" "$C_SUB"
tui_box_close
if [ "$PLAIN" = 0 ]; then tui_sound click 0.3; fi
