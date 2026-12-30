#!/usr/bin/env bash
# NixOS / Nix (flakes) bootstrap: installs user packages into the default profile.
# System-level bits (pipewire service, niri session, fonts) need configuration.nix;
# a ready snippet is printed after the package step.
set -euo pipefail
HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
. "$HERE/common.sh"

DISTRO_ID="nixos"
DISTRO_LABEL="NixOS / Nix (flakes)"
DISTRO_PM="nix profile"
CORE_PKGS=(
  niri quickshell pipewire wireplumber ffmpeg jq python3
  python3Packages.pillow python3Packages.pyyaml python3Packages.fonttools
  python3Packages.pygobject3 grim wtype libnotify fontconfig
  kitty foot alacritty rofi mako btop starship yazi lazygit
  zathura fastfetch mpv playerctl wl-clipboard cliphist matugen
  cava glow noto-fonts noto-fonts-emoji jetbrains-mono
  xdg-utils xwayland nautilus pavucontrol git curl unzip
  ffmpegthumbnailer poppler 7zip bat eza fd fzf ripgrep zoxide
  imagemagick socat python3Packages.pip firefox
)
DISTRO_NOTES=(
  "Uses: nix profile add nixpkgs#<pkg> (user profile; no sudo)."
  "For NixOS, declare packages/services in configuration.nix for a proper session: see the snippet below."
  "niri requires programs.niri.enable = true; pipewire requires services.pipewire.enable = true;"
  "quickshell is in nixpkgs; if a package is missing in your nixpkgs pin, update flakes."
)

nix_snippet() {
  cat <<'EOF'
{ pkgs, ... }:
{
  programs.niri.enable = true;
  services.pipewire = { enable = true; alsa.enable = true; pulse.enable = true; };
  services.displayManager.sddm.enable = true;   # or greetd
  fonts.packages = with pkgs; [ noto-fonts noto-fonts-emoji jetbrains-mono ];
  environment.systemPackages = with pkgs; [
    quickshell pipewire wireplumber ffmpeg jq python3 python3Packages.pillow
    python3Packages.pyyaml python3Packages.fonttools python3Packages.pygobject3
    grim wtype libnotify fontconfig kitty foot alacritty rofi mako btop
    starship yazi lazygit zathura fastfetch mpv playerctl wl-clipboard cliphist
    matugen cava glow xdg-utils xwayland nautilus pavucontrol git curl unzip
    ffmpegthumbnailer poppler 7zip bat eza fd fzf ripgrep zoxide
    imagemagick socat python3Packages.pip firefox
  ];
}
EOF
}

install_packages() {
  local sub="install"
  nix profile --help 2>&1 | grep -q 'profile add' && sub="add"
  local p failed=()
  if [ "$DRY" = 1 ]; then
    tui_info "[dry-run] nix profile ${sub} nixpkgs#<pkg> for: ${CORE_PKGS[*]}"
    return 0
  fi
  for p in "${CORE_PKGS[@]}"; do
    if ! nix profile "$sub" "nixpkgs#$p" >/dev/null 2>&1; then
      failed+=("$p")
    fi
  done
  if [ "${#failed[@]}" -gt 0 ]; then
    tui_warn "could not install: ${failed[*]}"
  else
    tui_ok "installed ${#CORE_PKGS[@]} nix packages into the user profile"
  fi
}

distro_post_install() {
  tui_box_open "configuration.nix SNIPPET"
  while IFS= read -r line; do tui_box_line "$line" "$C_SUB"; done < <(nix_snippet)
  tui_box_close
}

distro_main "$@"
