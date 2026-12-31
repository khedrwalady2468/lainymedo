# Installation & Maintenance (English)

## Requirements

- Wayland compositor: **Niri 26.04+**
- **Quickshell** + the **Serpantinum** shell. This repository ships an overlay
  of the modified shell **with its assets** (shaders, icon font, widgets,
  matugen templates, sounds, base themes). It can be copied into a fresh
  `~/.local/share/serpantinum` or applied over an existing install.
- Core tools: `python3`, `jq`, `ffmpeg` (hard preflight).
- Recommended: `quickshell`, `niri`, `fc-cache`, `pw-play`, `wpctl` (PipeWire),
  `matugen`, `mpv`, `playerctl`, `wl-clipboard`, `cliphist`, `imagemagick`,
  `socat`, `rofi`, `notify-send`, `grim`, `wtype`, `kitty`, `firefox`,
  `nautilus`, `curl`; optional `swaylock` for the `lain-lock` fallback.
- Optional apps with themed configs: kitty, foot, alacritty, rofi, mako, dunst,
  btop, starship, yazi, lazygit, zathura, fastfetch, mpv, Brave, Obsidian,
  Vesktop, BitChord Desktop.

## Quick install

```bash
git clone --depth 1 https://github.com/khedrwalady2468/lainymedo.git
cd lainymedo
./install.sh --dry-run          # preview counts, touches nothing
./install.sh                     # interactive on a TTY, otherwise installs all groups
./install.sh --with-tts          # also install Piper TTS + amy voice
```

Distro package helper (Arch/EndeavourOS, Debian/Ubuntu/Mint/Pop, Fedora,
openSUSE, Void, Alpine, Gentoo, NixOS):

```bash
./install-deps.sh --list-packages
./install-deps.sh --deps-only    # install packages only
./install-deps.sh                # packages + ./install.sh
./install.sh --deps              # package step from inside the installer
```

## Installer options

| Option | Meaning |
|--------|---------|
| `-n`, `--dry-run` | Show real per-file change/unchanged/backup counts, write nothing |
| `--only=GROUPS` | Comma list: `share` (`themes,shell,fonts,session`), `scripts`, `config`, config entry names (`niri,kitty,fish,...`) |
| `--skip-configs=LIST` | Config entries to leave untouched |
| `--configs=ask\|all\|none` | Ask per conflicting config (default on a TTY), replace all with backup, or skip configs |
| `-y`, `--yes` | Non-interactive: install all selected groups |
| `--force` | Continue even if required commands are missing |
| `--no-services` | Skip `fc-cache` and `systemctl --user` |
| `--with-wallpaper-rotation` | Opt in to `lain-wallpaper-rotate.timer` (15 min) |
| `--with-ambient` | Opt in to `lain-ambient.service` (requires `~/.local/share/music/lain`) |
| `--with-tts` | Install Piper TTS runtime + amy model (~330 MB, venv) |
| `--plain`, `--mute`, `--kitty`, `--no-kitty` | Lain TUI controls |
| `--uninstall` | Restore backups and remove files added by `install.sh` |

Safety model:

- Every conflicting file is backed up under `~/.lainymedo-backup-<timestamp>/`.
- Added/replaced files and new dirs are recorded in
  `~/.local/state/lainymedo/install-manifest.tsv` and `install-dirs.txt`.
- `/home/devilman` paths in shipped files are rewritten to `$HOME` on copy.
- `niri` config is validated before/after install when `niri` is available.
- Wallpaper rotation and ambient music services are **off by default**.
- System paths (SDDM, GRUB) are never modified by `install.sh`.

## Post-install (explicit, sudo)

### Session

Log out and choose **Niri / Lainymedo** at the display manager. `~/.dmrc` keeps
`Session=niri`; the `lainymedo` wrapper sets `LAIN_DESKTOP`, `LAIN_SHELL` and
`LAIN_THEME_DIR`.

### SDDM (own theme directory)

```bash
lain-sddm-install --layer layer-12    # default: active layer
lain-sddm-install --dry-run
lain-sddm-install --uninstall
```

Installs a self-contained theme into `/usr/share/sddm/themes/lainymedo/`
(`Main.qml` from the Copland OS v1.3.0 template, `background.png`,
`scanlines.png`, bundled fonts, `metadata.desktop` v2.0/Qt6,
`theme.conf`) and writes `/etc/sddm.conf.d/zz-lainymedo.conf` with
`[Theme] Current=lainymedo`. It never touches another SDDM theme such as
`ii-pixel`. Existing lainymedo theme/config are backed up under
`~/.local/state/lainymedo/sddm-backups/`. Layer switches update the staged
copy in `~/.local/share/lain-themes/layer-NN/sddm-Main.qml`; run
`lain-sddm-install` again after switching layers to refresh the installed
login theme.

### GRUB

```bash
lain-grub-install --dry-run
lain-grub-install
lain-grub-install --uninstall
```

Backs up `/etc/default/grub` to `/etc/default/grub.bak-YYYY-MM-DD`, checks
`theme.txt`, detects `/boot/grub` / `/boot/grub2` / `/boot/efi/grub`, keeps an
existing `GRUB_GFXMODE`, regenerates `grub.cfg` atomically, and can restore the
backup (or strip `GRUB_THEME` lines) on `--uninstall`.

### Optional app theming

- **Obsidian**: opt-in only;
  `lain-theme switch layer-NN --with-obsidian` (or `LAIN_WITH_OBSIDIAN=1`).
  It backs up `appearance.json` and appends the `lain-theme` snippet without
  discarding other settings. Default switches only write the shared snippet.
- **Brave**: `brave://extensions` → Developer mode → **Load unpacked** →
  `~/.local/share/lain-themes/brave-theme-current`.
- **BitChord Desktop (Revived)**: `lain-bitchord-theme` generates and applies
  `lain-bitchord-override.jar` with the Lain palette/pixel fonts; `lain-theme
  switch` calls it in the background when the override jar exists.
- **Ambient music**: put your own OST files in `~/.local/share/music/lain/`
  (see `docs/music-tracks.txt`; full `mp3`/`flac`/`ogg`/`m4a`/`opus` tracks are
  preferred and `wav` loops are only a fallback) then enable with
  `./install.sh --with-ambient` or
  `systemctl --user enable --now lain-ambient.service`.
- **Lock screen**: `Super+L` / `Super+Alt+X` / power key call `lain-lock`, which
  uses Serpantinum IPC and falls back to a layer-colored `swaylock` if the shell
  is not running; `--reauth` and `--freeze` map to the other lock actions.
- **Piper TTS**: `lain-voice-tts-install` creates a venv at
  `~/.local/share/lain-voice/venv`, installs pinned `piper-tts==1.9.3`, and
  downloads `en_US-amy-medium`.

## Layer switches and ownership

`lain-theme switch layer-NN` writes managed app configs with a
`generated by lainymedo` marker and backs up any unowned existing file first
to `~/.local/state/lainymedo/app-backups/<path>.orig`. It validates/stages the
Niri patch atomically, guards optional matugen, commits state last, and works
on a fresh `$HOME` across all 13 layers.

## Uninstall

```bash
./install.sh --uninstall --dry-run
./install.sh --uninstall
```

Restores replaced files from the install backup, removes files and empty dirs
recorded as created, and disables the user services. Backups are kept under
`~/.lainymedo-backup-*` for manual recovery. SDDM/GRUB are reverted separately
with `lain-sddm-install --uninstall` and `lain-grub-install --uninstall`.

## Verify

```bash
lain-doctor                 # 0 FAIL on a clean install; includes asset integrity
niri validate -c ~/.config/niri/config.kdl
```

## License split

- Original scripts, configs, docs, theme definitions: **MIT** (`LICENSE`,
  `LICENSE-MIT`).
- `share/serpantinum/` (Serpantinum-derived shell): **AGPL-3.0-or-later**
  (`LICENSE-AGPL-3.0`, `share/serpantinum/LICENSE.md`,
  `share/serpantinum/UPSTREAM.md`).
- Third-party art/fonts: not MIT; see `ASSETS.md` and `CREDITS.md`.
