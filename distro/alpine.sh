#!/bin/sh
# Alpine Linux (apk) bootstrap. Runs under /bin/sh to install bash first,
# then re-executes itself with bash for the shared TUI + installer.
set -e
SELF="$0"
if ! command -v bash >/dev/null 2>&1; then
  if [ "$(id -u)" -eq 0 ]; then
    apk add --no-cache bash
  elif command -v sudo >/dev/null 2>&1; then
    sudo apk add --no-cache bash
  elif command -v doas >/dev/null 2>&1; then
    doas apk add --no-cache bash
  else
    echo "lain-deps: install bash first: apk add bash" >&2
    exit 1
  fi
fi
if [ -z "${LAIN_ALPINE_BASH_REEXEC:-}" ]; then
  export LAIN_ALPINE_BASH_REEXEC=1
  exec bash "$SELF" "$@"
fi

set -euo pipefail
HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
. "$HERE/common.sh"

DISTRO_ID="alpine"
DISTRO_LABEL="Alpine Linux (edge / community)"
DISTRO_PM="apk"
# Alpine needs bash, sudo, shadow for login shells and community repo enabled.
CORE_PKGS=(
  bash sudo shadow
  niri quickshell pipewire wireplumber pipewire-pulse
  ffmpeg jq python3 py3-pillow py3-yaml py3-fonttools py3-gobject3
  grim wtype libnotify fontconfig kitty foot alacritty rofi mako
  btop starship yazi lazygit zathura zathura-pdf-mupdf fastfetch mpv
  playerctl wl-clipboard cliphist matugen cava glow
  noto-fonts noto-fonts-emoji font-jetbrains-mono
  xdg-utils xwayland nautilus pavucontrol
  git curl unzip ffmpegthumbnailer poppler 7zip bat eza fd fzf ripgrep zoxide
  imagemagick socat py3-pip firefox
)
DISTRO_NOTES=(
  "Alpine uses musl + busybox; run this from an edge install with the community repository enabled (/etc/apk/repositories)."
  "niri/quickshell availability depends on Alpine edge/community; missing packages are filtered and reported."
  "The script installs bash first (if needed) and re-executes itself with bash."
  "SDDM/GRUB theming and proprietary apps (BitChord, Brave) may need Flatpak or source builds on Alpine."
)

install_packages() {
  distro_run_cmd "apk update" "${SUDO[@]}" apk update || tui_warn "apk update failed — continuing"
  local avail=() missing=() p
  for p in "${CORE_PKGS[@]}"; do
    if apk search -e "$p" >/dev/null 2>&1; then avail+=("$p"); else missing+=("$p"); fi
  done
  if [ "$DRY" = 1 ]; then
    tui_info "[dry-run] ${SUDO[*]:+${SUDO[*]} }apk add --no-cache ${avail[*]:-${CORE_PKGS[*]}}"
  elif [ "${#avail[@]}" -gt 0 ]; then
    distro_run_cmd "installing ${#avail[@]} packages (apk)" "${SUDO[@]}" apk add --no-cache "${avail[@]}" || \
      tui_warn "apk returned an error — some packages may be missing"
  fi
  if [ "${#missing[@]}" -gt 0 ]; then
    tui_warn "not available in current apk repos: ${missing[*]}"
  fi
}

distro_main "$@"
