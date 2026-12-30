#!/usr/bin/env bash
# Void Linux (xbps) bootstrap
set -euo pipefail
HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
. "$HERE/common.sh"

DISTRO_ID="void"
DISTRO_LABEL="Void Linux"
DISTRO_PM="xbps-install"
CORE_PKGS=(
  niri quickshell pipewire wireplumber pipewire-pulse
  ffmpeg jq python3 python3-Pillow python3-yaml python3-fonttools python3-gobject
  grim wtype libnotify fontconfig kitty foot alacritty rofi mako
  btop starship yazi lazygit zathura zathura-pdf-mupdf fastfetch mpv
  playerctl wl-clipboard cliphist matugen cava glow
  noto-fonts-ttf noto-fonts-emoji jetbrains-mono
  xdg-utils xorg-server-xwayland nautilus pavucontrol
  git curl unzip ffmpegthumbnailer poppler 7zip bat eza fd fzf ripgrep zoxide
  imagemagick socat python3-pip firefox
)
DISTRO_NOTES=(
  "Uses xbps-install -Sy; missing packages are filtered via xbps-query -R."
  "Enable the multilib and nonfree repos with xbps-install void-repo-multilib void-repo-nonfree if you need extra codecs."
  "niri and quickshell are in current Void repos; if a package is absent, check xbps-query -Rs or build from source."
)

install_packages() {
  distro_run_cmd "syncing xbps repositories" "${SUDO[@]}" xbps-install -S || \
    tui_warn "xbps-install -S failed — continuing with cached index"
  local avail=() missing=() p
  for p in "${CORE_PKGS[@]}"; do
    if xbps-query -R "$p" >/dev/null 2>&1; then avail+=("$p"); else missing+=("$p"); fi
  done
  if [ "$DRY" = 1 ]; then
    tui_info "[dry-run] ${SUDO[*]:+${SUDO[*]} }xbps-install -Sy ${avail[*]:-${CORE_PKGS[*]}}"
  elif [ "${#avail[@]}" -gt 0 ]; then
    local args=(-Sy)
    [ "$YES" = 1 ] && args+=(-y)
    distro_run_cmd "installing ${#avail[@]} packages (xbps)" "${SUDO[@]}" xbps-install "${args[@]}" "${avail[@]}" || \
      tui_warn "xbps-install returned an error — some packages may be missing"
  fi
  if [ "${#missing[@]}" -gt 0 ]; then
    tui_warn "not available in current xbps repos: ${missing[*]}"
  fi
}

distro_main "$@"
