#!/usr/bin/env bash
# install-deps.sh — auto-detect the distro and install lainymedo's system deps,
# then run install.sh. Thin dispatcher around distro/<distro>.sh.
set -euo pipefail

REPO="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
KNOWN=(arch debian fedora opensuse void alpine gentoo nixos)
DISTRO=""

usage() {
  cat <<EOF
lainymedo • distro dependency bootstrap

Usage:
  ./install-deps.sh [distro] [options]

Distros (per-distro scripts live in distro/): ${KNOWN[*]}
If [distro] is omitted the script detects your distro from /etc/os-release.

Common options (passed to distro/<distro>.sh):
  --deps-only     Install packages only (do not run install.sh)
  --skip-deps     Skip packages and run install.sh directly
  --list-packages Print the package list for the selected distro and exit
  -n, --dry-run   Print commands without executing them
  -y, --yes       Non-interactive
      --plain     Plain output (no colors/boxes/sounds)
      --mute      Keep TUI, disable sound cues
      --with-tts  Forwarded to install.sh
      --no-services Forwarded to install.sh
  -h, --help      Show this help

Individual distro scripts are also runnable directly, e.g.:
  ./distro/arch.sh --deps-only
  ./distro/debian.sh --plain --no-services
  ./distro/fedora.sh --with-tts

After the overlay is installed, each distro script (without --deps-only) runs
./install.sh automatically. System-level SDDM/GRUB steps still need sudo and
are listed at the end of install.sh.
EOF
}

detect_distro() {
  local id="" like="" f="/etc/os-release"
  [ -r "$f" ] || { echo ""; return 0; }
  # shellcheck disable=SC1090
  . "$f"
  id="${ID:-}"; like="${ID_LIKE:-}"
  case " $id $like " in
    *" arch "*|*" endeavouros "*|*" manjaro "*|*" cachyos "*|*" garuda "*|*" artix "*) echo arch ;;
    *" debian "*|*" ubuntu "*|*" linuxmint "*|*" pop "*|*" kali "*|*" zorin "*|*" neon "*) echo debian ;;
    *" fedora "*|*" nobara "*|*" rhel "*|*" centos "*|*" rocky "*|*" almalinux "*|*" bazzite "*) echo fedora ;;
    *" opensuse "*|*" suse "*|*" sles "*) echo opensuse ;;
    *" void "*) echo void ;;
    *" alpine "*) echo alpine ;;
    *" gentoo "*|*" funtoo "*|*" calculate "*) echo gentoo ;;
    *" nixos "*) echo nixos ;;
    *) echo "" ;;
  esac
}

if [ "${1:-}" = "-h" ] || [ "${1:-}" = "--help" ]; then usage; exit 0; fi

# Optional positional distro name.
if [ $# -gt 0 ]; then
  case "$1" in
    -*) ;;
    arch|archlinux|endeavouros|manjaro|cachyos|garuda) DISTRO="arch"; shift ;;
    debian|ubuntu|mint|linuxmint|pop|popos|kali|zorin) DISTRO="debian"; shift ;;
    fedora|nobara|rhel|centos|rocky|almalinux|bazzite) DISTRO="fedora"; shift ;;
    opensuse|suse|sles|tumbleweed|leap) DISTRO="opensuse"; shift ;;
    void|voidlinux) DISTRO="void"; shift ;;
    alpine) DISTRO="alpine"; shift ;;
    gentoo|funtoo) DISTRO="gentoo"; shift ;;
    nixos|nix) DISTRO="nixos"; shift ;;
    all)
      echo "known distro scripts:"
      for d in "${KNOWN[@]}"; do printf '  distro/%s.sh\n' "$d"; done
      exit 0 ;;
    *)
      echo "install-deps: unknown distro '$1' (known: ${KNOWN[*]})" >&2
      usage >&2
      exit 2 ;;
  esac
fi

if [ -z "$DISTRO" ]; then
  DISTRO="$(detect_distro)"
fi
if [ -z "$DISTRO" ]; then
  cat >&2 <<EOF
install-deps: could not detect your distro from /etc/os-release.
Run one of the scripts directly:
$(for d in "${KNOWN[@]}"; do printf '  ./distro/%s.sh\n' "$d"; done)
or pass the distro name: ./install-deps.sh <distro> [options]
EOF
  exit 1
fi

SCRIPT="$REPO/distro/$DISTRO.sh"
[ -f "$SCRIPT" ] || { echo "install-deps: missing $SCRIPT" >&2; exit 1; }
exec bash "$SCRIPT" "$@"
