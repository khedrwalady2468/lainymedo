#!/usr/bin/env bash
# Arch Linux • EndeavourOS • Manjaro • CachyOS • Garuda bootstrap
set -euo pipefail
HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
. "$HERE/common.sh"

DISTRO_ID="arch"
DISTRO_LABEL="Arch Linux / EndeavourOS / Manjaro"
DISTRO_PM="pacman (+ yay / paru for AUR)"
# Packages present in the official Arch [extra]/[community] repos.
CORE_PKGS=(
  niri quickshell pipewire wireplumber pipewire-pulse pipewire-alsa
  ffmpeg jq python python-pillow python-yaml python-fonttools python-gobject
  grim wtype libnotify fontconfig kitty foot alacritty rofi mako
  btop starship yazi lazygit zathura zathura-pdf-mupdf fastfetch mpv
  playerctl wl-clipboard cliphist matugen cava glow
  noto-fonts noto-fonts-emoji ttf-jetbrains-mono
  xdg-utils xorg-xwayland nautilus pavucontrol
  git curl unzip ffmpegthumbnailer poppler 7zip bat eza fd fzf ripgrep zoxide
  imagemagick socat python-pip firefox
)
# Built from source / AUR when a helper exists; optional.
AUR_PKGS=(
  mpvpaper
)
DISTRO_NOTES=(
  "EndeavourOS/Manjaro/CachyOS users: same packages, same command."
  "AUR helper yay or paru is used only for mpvpaper (optional ambient music)."
  "BitChord Desktop (Revived) is a separate AUR/GitHub install; lain-bitchord-theme skins it once present."
)

install_packages() {
  local avail=() missing=() p
  for p in "${CORE_PKGS[@]}"; do
    if pacman -Si "$p" >/dev/null 2>&1; then avail+=("$p"); else missing+=("$p"); fi
  done
  if [ "${#avail[@]}" -gt 0 ]; then
    local args=(-S --needed)
    [ "$YES" = 1 ] && args+=(--noconfirm)
    distro_run_cmd "installing ${#avail[@]} official packages (pacman)" "${SUDO[@]}" pacman "${args[@]}" "${avail[@]}" || \
      tui_warn "pacman returned an error — some packages may be missing"
  fi
  if [ "${#missing[@]}" -gt 0 ]; then
    tui_warn "not in enabled repos: ${missing[*]}"
    tui_note "enable multilib/extra or install them manually if needed"
  fi
  if [ "${#AUR_PKGS[@]}" -gt 0 ]; then
    local helper=""
    command -v yay >/dev/null 2>&1 && helper="yay"
    [ -z "$helper" ] && command -v paru >/dev/null 2>&1 && helper="paru"
    if [ -n "$helper" ]; then
      local aargs=(-S --needed)
      [ "$YES" = 1 ] && aargs+=(--noconfirm)
      distro_run_cmd "installing optional AUR packages (${helper})" "$helper" "${aargs[@]}" "${AUR_PKGS[@]}" || \
        tui_warn "AUR step failed — optional packages skipped"
    elif [ "$DRY" = 1 ]; then
      tui_info "[dry-run] ${SUDO[*]:+${SUDO[*]} }pacman -S --needed --noconfirm ${CORE_PKGS[*]}"
      tui_info "[dry-run] (AUR, optional) ${AUR_PKGS[*]} via yay/paru"
    else
      tui_warn "no yay/paru found — skipped optional AUR packages: ${AUR_PKGS[*]}"
    fi
  fi
}

distro_main "$@"
