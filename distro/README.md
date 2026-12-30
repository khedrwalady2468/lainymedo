# distro/ — per-distribution package scripts

`install-deps.sh` at the repository root detects the distribution, picks the matching script from this directory and runs it. Each script installs the package set the desktop needs, using that distribution's own package manager and package names.

| Script | Distribution family |
|--------|---------------------|
| `arch.sh` | Arch, EndeavourOS, Manjaro |
| `debian.sh` | Debian, Ubuntu, Mint, Pop!_OS |
| `fedora.sh` | Fedora |
| `opensuse.sh` | openSUSE Tumbleweed / Leap |
| `void.sh` | Void Linux |
| `alpine.sh` | Alpine |
| `gentoo.sh` | Gentoo |
| `nixos.sh` | NixOS |
| `common.sh` | Shared helpers: package list, presence checks, the call into `scripts/lain-tui.sh` for the same terminal styling |

Used from the repository root:

```bash
./install-deps.sh --list-packages     # show what would be installed
./install-deps.sh --deps-only         # packages only
./install-deps.sh                     # packages, then ./install.sh
./install.sh --deps                   # the same package step from inside the installer
```

These scripts only install packages. They do not copy anything into `$HOME` and they do not touch system configuration — that is `install.sh`, and the two sudo steps (`lain-sddm-install`, `lain-grub-install`) stay manual by design.

When a package is missing from a distribution's repositories under the name used here, the script reports it and carries on; the installer's own preflight then tells you which required tool is still missing.
