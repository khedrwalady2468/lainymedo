#!/usr/bin/env bash
# openSUSE Tumbleweed / Leap / SLES (zypper) bootstrap
set -euo pipefail
HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
. "$HERE/common.sh"

DISTRO_ID="opensuse"
DISTRO_LABEL="openSUSE Tumbleweed / Leap"
DISTRO_PM="zypper"
CORE_PKGS=(
  niri quickshell pipewire wireplumber pipewire-pulseaudio
  ffmpeg jq python3 python3-Pillow python3-PyYAML python3-fonttools python3-gobject
  grim wtype libnotify-tools fontconfig kitty foot alacritty rofi mako
  btop starship yazi lazygit zathura zathura-pdf-mupdf fastfetch mpv
  playerctl wl-clipboard cliphist matugen cava glow
  noto-sans-fonts noto-colors-emoji-fonts jetbrains-mono-fonts
  xdg-utils xwayland nautilus pavucontrol
  git curl unzip ffmpegthumbnailer poppler-tools 7zip bat eza fd fzf ripgrep zoxide
  ImageMagick socat python3-pip python3-venv firefox
)
DISTRO_NOTES=(
  "Uses zypper --non-interactive install; missing packages are filtered via zypper info."
  "Tumbleweed has the newest niri/quickshell; on Leap add the X11:Wayland and devel:languages:python OBS repos or build quickshell from source."
  "Packages from Packman (ffmpeg/mpv codecs) can be used instead of the OSS build."
)

install_packages() {
  local avail=() missing=() p
  for p in "${CORE_PKGS[@]}"; do
    if zypper --non-interactive info "$p" >/dev/null 2>&1; then avail+=("$p"); else missing+=("$p"); fi
  done
  if [ "$DRY" = 1 ]; then
    tui_info "[dry-run] ${SUDO[*]:+${SUDO[*]} }zypper --non-interactive install ${avail[*]:-${CORE_PKGS[*]}}"
  elif [ "${#avail[@]}" -gt 0 ]; then
    distro_run_cmd "installing ${#avail[@]} packages (zypper)" \
      "${SUDO[@]}" zypper --non-interactive install "${avail[@]}" || \
      tui_warn "zypper returned an error — some packages may be missing"
  fi
  if [ "${#missing[@]}" -gt 0 ]; then
    tui_warn "not available in current zypper repos: ${missing[*]}"
  fi
}

distro_main "$@"
