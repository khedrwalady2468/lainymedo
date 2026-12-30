#!/usr/bin/env bash
# Gentoo / Funtoo / Calculate (Portage) bootstrap
set -euo pipefail
HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
. "$HERE/common.sh"

DISTRO_ID="gentoo"
DISTRO_LABEL="Gentoo Linux (Portage)"
DISTRO_PM="emerge"
CORE_PKGS=(
  gui-wm/niri gui-apps/quickshell
  media-video/pipewire media-video/wireplumber
  media-video/ffmpeg app-misc/jq dev-lang/python dev-python/pillow
  dev-python/pyyaml dev-python/fonttools dev-python/pygobject
  gui-apps/grim gui-apps/wtype x11-libs/libnotify media-fonts/fontconfig
  x11-terms/kitty x11-terms/foot x11-terms/alacritty x11-misc/rofi x11-misc/mako
  sys-process/btop app-shells/starship app-misc/yazi dev-vcs/lazygit
  app-text/zathura app-text/zathura-pdf-mupdf app-misc/fastfetch media-video/mpv
  app-misc/playerctl x11-misc/wl-clipboard x11-misc/cliphist x11-misc/matugen
  media-sound/cava app-misc/glow media-fonts/noto media-fonts/noto-emoji
  media-fonts/jetbrains-mono x11-misc/xdg-utils x11-base/xwayland
  gnome-base/nautilus media-sound/pavucontrol dev-vcs/git net-misc/curl
  app-arch/unzip media-video/ffmpegthumbnailer app-text/poppler app-arch/7zip
  sys-apps/bat sys-apps/eza sys-apps/fd sys-apps/fzf sys-apps/ripgrep
  app-shells/zoxide app-shells/bash app-admin/sudo
  media-gfx/imagemagick net-misc/socat www-client/firefox
)
DISTRO_NOTES=(
  "Uses emerge --ask=n --keep-going=y to install available atoms; unavailable ones are reported."
  "niri/quickshell/matugen may live in the ::guru overlay: emerge --ask=n app-eselect/eselect-repository && eselect repository enable guru && emaint sync -r guru."
  "Enable the wayland USE flag on relevant packages and re-emerge if needed; pipewire needs elogind/openrc service setup."
  "Gentoo is source-based — expect a long first build."
)

install_packages() {
  if [ "$DRY" = 1 ]; then
    tui_info "[dry-run] ${SUDO[*]:+${SUDO[*]} }emerge --ask=n --keep-going=y ${CORE_PKGS[*]}"
    return 0
  fi
  distro_run_cmd "emerging ${#CORE_PKGS[@]} atoms (Portage)" \
    "${SUDO[@]}" emerge --ask=n --keep-going=y "${CORE_PKGS[@]}" || \
    tui_warn "emerge reported missing/failed atoms — review the output above"
}

distro_main "$@"
