#!/usr/bin/env bash
# Fedora 41+ • Nobara • Bazzite • RHEL-family (dnf) bootstrap
set -euo pipefail
HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
. "$HERE/common.sh"

DISTRO_ID="fedora"
DISTRO_LABEL="Fedora / Nobara / dnf family"
DISTRO_PM="dnf"
CORE_PKGS=(
  niri quickshell pipewire wireplumber pipewire-pulseaudio
  ffmpeg-free jq python3 python3-pillow python3-pyyaml python3-fonttools python3-gobject
  grim wtype libnotify fontconfig kitty foot alacritty rofi mako
  btop starship yazi lazygit zathura zathura-pdf-mupdf fastfetch mpv
  playerctl wl-clipboard cliphist matugen cava glow
  google-noto-sans-fonts google-noto-color-emoji-fonts jetbrains-mono-fonts
  xdg-utils xorg-x11-server-Xwayland nautilus pavucontrol
  git curl unzip ffmpegthumbnailer poppler-utils p7zip bat eza fd-find fzf ripgrep zoxide
  ImageMagick socat python3-pip firefox
)
DISTRO_NOTES=(
  "Uses dnf install -y; unavailable packages are filtered and skipped."
  "niri is packaged in Fedora 41+ (and COPR updates); quickshell/matugen may need COPR: enable a COPR such as lionheartp/Hyprland or build quickshell from source."
  "For full codec support swap ffmpeg-free for ffmpeg from RPM Fusion (optional)."
  "Nobara/Bazzite: on immutable Bazzite install packages with rpm-ostree override/rebasing instead of dnf."
)

install_packages() {
  local avail=() missing=() p
  for p in "${CORE_PKGS[@]}"; do
    if dnf -q list --available "$p" >/dev/null 2>&1 || dnf -q list --installed "$p" >/dev/null 2>&1; then
      avail+=("$p")
    else
      missing+=("$p")
    fi
  done
  if [ "$DRY" = 1 ]; then
    tui_info "[dry-run] ${SUDO[*]:+${SUDO[*]} }dnf install -y ${avail[*]:-${CORE_PKGS[*]}}"
  elif [ "${#avail[@]}" -gt 0 ]; then
    local args=(-y install)
    distro_run_cmd "installing ${#avail[@]} packages (dnf)" "${SUDO[@]}" dnf "${args[@]}" "${avail[@]}" || \
      tui_warn "dnf returned an error — some packages may be missing"
  fi
  if [ "${#missing[@]}" -gt 0 ]; then
    tui_warn "not available in current dnf repos: ${missing[*]}"
  fi
}

distro_main "$@"
