#!/usr/bin/env bash
# distro/common.sh — shared helpers for the lainymedo per-distro bootstraps.
# Sourced by distro/<distro>.sh and install-deps.sh.

DISTRO_COMMON_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO="$(cd "$DISTRO_COMMON_DIR/.." && pwd)"
export LAIN_REPO="$REPO"

# shellcheck source=../scripts/lain-tui.sh
. "$REPO/scripts/lain-tui.sh"

DISTRO_ID=""
DISTRO_LABEL="Linux"
CORE_PKGS=()
AUR_PKGS=()
DISTRO_NOTES=()
DISTRO_PM=""
DEPS_ONLY=0
DRY=0
YES=0
SKIP_DEPS=0
LIST_ONLY=0
PLAIN=0
MUTE=0
FORWARD_ARGS=()
SUDO=()
DISTRO_EXTRA_ARGS=()

distro_die() { printf 'lain-deps: %s\n' "$*" >&2; exit 1; }

distro_usage() {
  cat <<EOF
lainymedo • ${DISTRO_LABEL} bootstrap

Usage:
  ./distro/${DISTRO_ID}.sh [options] [-- install.sh options]

Options:
      --deps-only     Only install system packages, do not run install.sh
      --skip-deps     Skip package installation, run install.sh directly
      --list-packages Print the package list and exit
  -n, --dry-run       Print commands without running them
  -y, --yes           Non-interactive (pass --noconfirm / -y to the package manager)
      --plain         Plain output (same as install.sh --plain)
      --mute          Disable TUI sounds
      --no-services   Forwarded to install.sh
      --with-tts      Forwarded to install.sh
  -h, --help          Show this help

Packages are filtered against the repositories that actually exist on this
machine; unavailable or optional packages are reported as warnings and do not
abort the overlay installation.
EOF
}

distro_parse_args() {
  while [ $# -gt 0 ]; do
    case "$1" in
      --deps-only) DEPS_ONLY=1 ;;
      --skip-deps) SKIP_DEPS=1 ;;
      --list-packages) LIST_ONLY=1 ;;
      -n|--dry-run) DRY=1; FORWARD_ARGS+=(--dry-run) ;;
      -y|--yes) YES=1 ;;
      --plain) PLAIN=1; FORWARD_ARGS+=(--plain) ;;
      --mute) MUTE=1; FORWARD_ARGS+=(--mute) ;;
      --no-services|--with-tts|--no-kitty|--kitty)
        FORWARD_ARGS+=("$1") ;;
      --)
        shift
        while [ $# -gt 0 ]; do FORWARD_ARGS+=("$1"); shift; done
        return 0 ;;
      -h|--help) distro_usage; exit 0 ;;
      *) distro_die "unknown option: $1 (try --help)" ;;
    esac
    shift
  done
}

distro_init_tui() {
  export LAIN_TUI_PLAIN="$PLAIN"
  export LAIN_TUI_MUTE="$MUTE"
  TUI_PLAIN="$PLAIN"
  TUI_MUTE="$MUTE"
  [ "$DRY" = 1 ] && { export LAIN_TUI_FAST=1; TUI_FAST=1; }
  tui_color_init
  tui_glyphs
  tui_sound_init
}

distro_init_sudo() {
  if [ "${EUID:-$(id -u)}" -eq 0 ]; then
    SUDO=()
    return 0
  fi
  if command -v sudo >/dev/null 2>&1; then
    SUDO=(sudo)
  elif command -v doas >/dev/null 2>&1; then
    SUDO=(doas)
  else
    distro_die "need root, sudo, or doas to install system packages"
  fi
  [ "$DRY" = 1 ] && return 0
  if [ "${SUDO[0]}" = sudo ]; then
    if ! sudo -n true 2>/dev/null; then
      if [ -t 0 ] || [ -r /dev/tty ]; then
        tui_info "sudo may ask for your password once"
        sudo -v || distro_die "sudo authentication failed"
      else
        distro_die "sudo needs a password; run in a terminal or as root"
      fi
    fi
  else
    if ! doas -n true 2>/dev/null; then
      doas true || distro_die "doas authentication failed"
    fi
  fi
}

distro_confirm() {
  [ "$YES" = 1 ] && return 0
  [ "$DRY" = 1 ] && return 0
  if [ ! -t 0 ]; then
    distro_die "refusing to touch system packages without a TTY — rerun with --yes or --dry-run"
  fi
  printf '  %sInstall system packages with %s? [Y/n]%s ' "${C_CREAM}" "$DISTRO_PM" "${TUI_RESET}"
  local ans=""
  read -r ans || ans=""
  case "$ans" in n|N|no|NO) return 1 ;; *) return 0 ;; esac
}

distro_run_cmd() {
  local label="$1"; shift
  if [ "$DRY" = 1 ]; then
    tui_info "[dry-run] $*"
    return 0
  fi
  tui_sound click 0.2
  if [ "${LAIN_DEPS_VERBOSE:-0}" = 1 ] || [ "$PLAIN" = 1 ] || [ ! -t 1 ]; then
    tui_info "$label"
    "$@"
  else
    tui_spin_run "$label" "$@"
  fi
}

distro_notes() {
  if [ "${#DISTRO_NOTES[@]}" -gt 0 ]; then
    tui_box_open "NOTES // ${DISTRO_LABEL}"
    local n
    for n in "${DISTRO_NOTES[@]}"; do tui_box_wrap "$n" "$C_CREAM"; done
    tui_box_close
  fi
}

distro_main() {
  distro_parse_args "$@"
  distro_init_tui

  if [ "$LIST_ONLY" = 1 ]; then
    printf '%s\n' "${CORE_PKGS[@]}"
    if [ "${#AUR_PKGS[@]}" -gt 0 ]; then
      printf '%s\n' "${AUR_PKGS[@]}"
    fi
    exit 0
  fi

  tui_banner "distro bootstrap :: ${DISTRO_LABEL}"
  tui_item "package manager" "${DISTRO_PM}" "$C_SUB"
  tui_item "repo" "$REPO" "$C_SUB"
  if [ "$DRY" = 1 ]; then
    tui_item "mode" "DRY RUN — nothing will be installed" "$C_PINK"
  fi
  if [ "$PLAIN" = 0 ]; then tui_sound startup 0.4; fi

  if [ "$SKIP_DEPS" = 0 ] && [ "$DEPS_ONLY" = 0 ]; then
    tui_stage "1/2" "PACKAGES" "${#CORE_PKGS[@]} requested · ${DISTRO_PM}"
    distro_notes
    distro_init_sudo
    if distro_confirm; then
      install_packages
      if [ "$DRY" = 0 ]; then tui_ok "system package step finished"; fi
    else
      tui_warn "package installation skipped"
    fi
    tui_stage_end
  elif [ "$DEPS_ONLY" = 1 ]; then
    tui_stage "1/1" "PACKAGES" "${#CORE_PKGS[@]} requested · ${DISTRO_PM}"
    distro_notes
    distro_init_sudo
    if distro_confirm; then
      install_packages
      if [ "$DRY" = 0 ]; then tui_ok "system package step finished"; fi
    else
      tui_warn "package installation skipped"
    fi
    tui_stage_end
    if declare -F distro_post_install >/dev/null 2>&1; then distro_post_install || true; fi
    tui_box_open "PACKAGES DONE"
    tui_box_wrap "Now run: ./install.sh $([ "$PLAIN" = 1 ] && echo '--plain ')${FORWARD_ARGS[*]:-}" "$C_TEXT"
    tui_box_close
    if [ "$PLAIN" = 0 ]; then tui_sound notify 0.4; fi
    exit 0
  fi

  # Hand off to the overlay installer.
  if [ "$SKIP_DEPS" = 1 ]; then
    tui_stage "1/1" "PACKAGES" "skipped (--skip-deps)"
    tui_stage_end
  else
    tui_stage "2/2" "LAINYMEDO OVERLAY" "./install.sh ${FORWARD_ARGS[*]:-}"
    tui_stage_end
  fi
  if [ ! -f "$REPO/install.sh" ]; then
    distro_die "install.sh not found in $REPO"
  fi
  if declare -F distro_post_install >/dev/null 2>&1; then distro_post_install || true; fi
  exec bash "$REPO/install.sh" "${FORWARD_ARGS[@]}"
}
