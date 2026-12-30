#!/usr/bin/env bash
# Debian 13+ • Ubuntu 24.04+ • Linux Mint • Pop!_OS • Kali • Zorin bootstrap
set -euo pipefail
HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
. "$HERE/common.sh"

DISTRO_ID="debian"
DISTRO_LABEL="Debian / Ubuntu / Mint / Pop!_OS"
DISTRO_PM="apt"
CORE_PKGS=(
  niri quickshell pipewire wireplumber pipewire-pulse pipewire-audio
  ffmpeg jq python3 python3-pil python3-yaml python3-fonttools python3-gi
  grim wtype libnotify-bin fontconfig kitty foot alacritty rofi mako-notifier
  btop starship yazi lazygit zathura zathura-pdf-mupdf fastfetch mpv
  playerctl wl-clipboard cliphist matugen cava glow
  fonts-noto-core fonts-noto-color-emoji fonts-jetbrains-mono
  xdg-utils xwayland nautilus pavucontrol
  git curl unzip ffmpegthumbnailer poppler-utils 7zip bat eza fd-find fzf ripgrep zoxide
  imagemagick socat python3-pip python3-venv firefox
)
DISTRO_NOTES=(
  "Uses apt-get with DEBIAN_FRONTEND=noninteractive and --no-install-recommends."
  "niri / quickshell / matugen / yazi may come from newer Debian testing/unstable, Ubuntu 25.10+, or upstream repos; missing ones are reported and skipped."
  "On Ubuntu 24.04 add a newer Wayland stack (niri/quickshell) from upstream PPA/source before logging into the Niri session."
  "Kali/Mint/Pop follow the same apt path."
)

install_packages() {
  distro_run_cmd "apt-get update" env DEBIAN_FRONTEND=noninteractive "${SUDO[@]}" apt-get update -y || \
    tui_warn "apt-get update failed — continuing with cached package lists"
  local avail=() missing=() p
  for p in "${CORE_PKGS[@]}"; do
    if apt-cache show "$p" >/dev/null 2>&1; then avail+=("$p"); else missing+=("$p"); fi
  done
  if [ "$DRY" = 1 ]; then
    tui_info "[dry-run] ${SUDO[*]:+${SUDO[*]} }apt-get install -y --no-install-recommends ${avail[*]:-${CORE_PKGS[*]}}"
  elif [ "${#avail[@]}" -gt 0 ]; then
    distro_run_cmd "installing ${#avail[@]} packages (apt-get)" \
      env DEBIAN_FRONTEND=noninteractive "${SUDO[@]}" apt-get install -y --no-install-recommends "${avail[@]}" || \
      tui_warn "apt-get returned an error — some packages may be missing"
  fi
  if [ "${#missing[@]}" -gt 0 ]; then
    tui_warn "not available in current apt sources: ${missing[*]}"
    tui_note "see NOTES above for niri/quickshell/matugen on older releases"
  fi
}

distro_main "$@"
