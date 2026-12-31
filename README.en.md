# lainymedo

> **Serial Experiments Lain × Niri + Serpantinum**
> *Present day, present time.*

A Lain-themed customization **overlay** for **Niri 26.04** and the **Serpantinum (Quickshell)** shell: 13 episode **LAYER** theme suites — each with its own palette, fonts, wallpapers, SDDM template, lock quote, music, SFX and per-app themes — plus a CRT overlay, NAVI voice cues, a Present Day splash, a stacked Layer picker, and theming for terminals, GTK/Qt, editors and chat apps. The repo includes a modified copy of the Serpantinum shell with the base assets it needs (AGPL-3.0-or-later).

<p align="center">
  <img src="screenshots/desktop.webp" alt="lainymedo desktop — Layer:12 LANDSCAPE" width="900">
</p>

<table>
  <tr>
    <td width="50%"><img src="screenshots/lain-guide.webp" alt="LAIN OS settings tab"></td>
    <td width="50%"><img src="screenshots/layer-picker.webp" alt="13 Layer picker"></td>
  </tr>
  <tr>
    <td align="center"><sub>LAIN OS tab inside Settings</sub></td>
    <td align="center"><sub>The 13 LAYER picker</sub></td>
  </tr>
</table>

<p align="center">
  <img src="screenshots/splash.webp" alt="Present Day splash" width="700">
  <br><sub>Startup splash: <code>present day, present time</code> voice cue, then the active layer cue</sub>
</p>

## Screenshots

All screenshots are from the live desktop (1920×1080 and 1600×900) after installation. Network identifiers are blurred in the Network shot, and the Clipboard shot is intentionally omitted because it contains personal clipboard history.

### Shell & panels

<table>
  <tr>
    <td width="50%"><img src="screenshots/panels/launcher.webp" alt="Launcher"></td>
    <td width="50%"><img src="screenshots/panels/wallpaper.webp" alt="Wallpaper picker"></td>
  </tr>
  <tr>
    <td width="50%"><img src="screenshots/panels/calendar.webp" alt="Calendar &amp; weather"></td>
    <td width="50%"><img src="screenshots/panels/music.webp" alt="Music player panel"></td>
  </tr>
  <tr>
    <td width="50%"><img src="screenshots/panels/system.webp" alt="System panel"></td>
    <td width="50%"><img src="screenshots/panels/network.webp" alt="Network panel"></td>
  </tr>
  <tr>
    <td width="50%"><img src="screenshots/panels/volume.webp" alt="Volume panel"></td>
    <td width="50%"><img src="screenshots/panels/notifications.webp" alt="Notification center"></td>
  </tr>
</table>

### The 13 layers

<p align="center">
  <img src="screenshots/layers/overview.webp" alt="Overview of all 13 layers" width="900">
</p>

<details>
<summary>All 13 layer screenshots at full 1920×1080</summary>
<table>
  <tr><td><img src="screenshots/layers/layer-01.webp" alt="Layer 01 WEIRD"></td><td><img src="screenshots/layers/layer-02.webp" alt="Layer 02 GIRLS"></td><td><img src="screenshots/layers/layer-03.webp" alt="Layer 03 PSYCHE"></td><td><img src="screenshots/layers/layer-04.webp" alt="Layer 04 RELIGION"></td></tr>
  <tr><td><img src="screenshots/layers/layer-05.webp" alt="Layer 05 DISTORTION"></td><td><img src="screenshots/layers/layer-06.webp" alt="Layer 06 KIDS"></td><td><img src="screenshots/layers/layer-07.webp" alt="Layer 07 SOCIETY"></td><td><img src="screenshots/layers/layer-08.webp" alt="Layer 08 RUMORS"></td></tr>
  <tr><td><img src="screenshots/layers/layer-09.webp" alt="Layer 09 PROTOCOL"></td><td><img src="screenshots/layers/layer-10.webp" alt="Layer 10 LOVE"></td><td><img src="screenshots/layers/layer-11.webp" alt="Layer 11 INFORNOGRAPHY"></td><td><img src="screenshots/layers/layer-12.webp" alt="Layer 12 LANDSCAPE"></td></tr>
  <tr><td><img src="screenshots/layers/layer-13.webp" alt="Layer 13 EGO"></td></tr>
</table>
</details>

### Apps & other screens

<table>
  <tr>
    <td width="50%"><img src="screenshots/terminal.webp" alt="Kitty terminal themed"></td>
    <td width="50%"><img src="screenshots/files.webp" alt="Nautilus themed"></td>
  </tr>
  <tr>
    <td width="50%"><img src="screenshots/sddm.webp" alt="SDDM login theme"></td>
    <td width="50%"><img src="screenshots/dual-screen-right.webp" alt="Second output DP-3"></td>
  </tr>
</table>

---

## Features

- **13 LAYER suites**: antique cyan/blue palette with cream/pink accents, pixel fonts, 1920×1080 + 1600×900 wallpapers, per-layer SDDM theme, lock quote, SFX, ambient music and app themes.
- **lainymedo identity**: branded Niri wrapper (`lainymedo`), Wayland session file, `LAIN_DESKTOP` / `LAIN_SHELL` / `LAIN_THEME_DIR` environment, custom config header; `.dmrc` stays `Session=niri` so the session always launches.
- **Lain-skinned Serpantinum shell**: TopBar, SideBar, Launcher, Dock, OSD, System Panel, Notifications, Lock Screen and Guide Popup restyled with accents, rails, corner ticks and the active layer palette; a new **LAIN OS** tab in Settings with the 13 layers, CRT/Voice toggles and diagnostics; a responsive `L//NN` **Lain Face** in the bar.
- **CRT overlay**: per-output scanlines + vignette (`LainCrt.qml`), toggle live.
- **NAVI voices & SFX**: original 4.32s `present-day.wav` generated locally with Piper TTS (`present day` then `present time`; no anime audio), synced with the splash text (`present time` fades in at 0.63 of the timeline), waits up to 2s for the PipeWire default sink, then chains the active layer cue; 19 Piper-generated voice cues (13 layer names + `os-ready`, `process-start`, `process-ready`, `lock`, `unlock`, `layer-changed`); 48 kHz stereo remastered SFX masters (`click`, `notify`, `denied`, `startup`, `welcome`) with **distinct per-layer `click.wav`/`notify.wav` variations** (pitch/tone per layer, not identical copies) and system-slot mappings; `lain-voice say "any text"` local TTS. Note: 17 upstream Serpantinum WAVs outside `sounds/lain/` keep their original rates (44.1/22.05/11.025 kHz).
- **NAVI WIRED CONSOLE**: `lain-wired` (`Super+Alt+G`) opens the 5-tab NAVI-07X console (WIRED / MAIL / SCOPE / ARCHIVE / CMD); `lain-wired --ambient` (`Super+Alt+Shift+G`) opens the multi-monitor Wired Ambient screensaver. The Lain Face bar badge exposes both on right/middle click.
- **DEAD LETTER OFFICE**: `lain-letters` (`Super+Alt+Shift+E`) — a 28-night serial of undeliverable letters, notices, obituaries and transcripts, one per night, with NAVI's margin notes and `manual` (Field Manual Copy 3). Silent text by default, optional `--voice`; no timer, no network, no reading your files; state in `~/.local/state/lainymedo/story/`. Full design notes: [`docs/ideas.md`](docs/ideas.md) (Arabic).
- **Silence switch**: `lain-off` (`Super+Alt+Shift+L`) silences every Lain layer in one command — voices, SFX, notification sound, CRT, ambient music, wallpaper rotation and open Lain overlays; `lain-on` restores exactly what was on. `lain-theme switch` respects the quiet flag too, so switching layers cannot undo silence.
- **Copland OS lock screen**: redesigned fast static lock (Backdrop / Clock / Dashboard / PowerControls, no slow grim capture) with `lain-lock` as a reliable wrapper (`Super+L` / `Super+Alt+X` / power key) and a layered-color swaylock fallback if Quickshell is down.
- **Layer picker** (`Super+Alt+T`): stacked anime-style selector, keyboard driven, `Esc` to close.
- **Wallpapers**: 2 per layer + 27 curated HQ wallpapers in `hq/` (each in both resolutions; the latest 5 are from Fauux and LainOS); optional 15-minute rotation via `lain-wallpaper-rotate.timer` (opt-in with `--with-wallpaper-rotation`); rotation defaults to HQ only (`--all` adds the generated layer wallpapers).
- **SDDM + GRUB**: per-layer self-contained SDDM QML (Copland OS v1.3.0, `layer-NN/sddm-Main.qml`); `lain-sddm-install` installs it into its own `/usr/share/sddm/themes/lainymedo/` directory with bundled fonts/background/`scanlines.png` (metadata 2.0 / Qt 6, never touching `ii-pixel`) and supports `--dry-run`/`--uninstall`. Staged `grub/lainymedo` theme with `lain-grub-install` (backup + `--dry-run`/`--uninstall`).
- **Per-app theming**: Brave (extension manifest), GTK 3/4, Qt5/Qt6, btop, Zathura, Rofi, Mako, Dunst, Yazi, Lazygit, Starship, Alacritty, Kitty, Foot, Vesktop/Vencord QuickCSS, Obsidian snippet, Fastfetch, fish — all using **Departure Mono / Pixelify Sans / Silkscreen**.
- **Maintenance tools**: `lain-doctor` (full self-check including shell asset integrity, `present-day.wav` duration/energy health, 48 kHz Lain masters, distinct per-layer SFX, new QMLs/scripts, 27 HQ pairs), `lain-theme crt|voice|status|doctor`, silent test switches via `LAIN_THEME_QUIET=1`.

---

## Layers

| # | Layer | Quote |
|---|-------|-------|
| 01 | WEIRD | I GOT AN E-MAIL |
| 02 | GIRLS | WHO IS THE USER? |
| 03 | PSYCHE | I'M NOT LAIN |
| 04 | RELIGION | GOD IS IN THE WIRED |
| 05 | DISTORTION | THIS ISN'T REAL |
| 06 | KIDS | I'LL ALWAYS BE HERE |
| 07 | SOCIETY | NO MATTER WHERE YOU GO, EVERYONE'S CONNECTED |
| 08 | RUMORS | RUMORS SPREAD IN THE WIRED |
| 09 | PROTOCOL | PROTOCOL |
| 10 | LOVE | I LOVE YOU, LAIN |
| 11 | INFORNOGRAPHY | THE WIRED IS EVERYWHERE |
| 12 | LANDSCAPE | EVERYTHING IS CONNECTED |
| 13 | EGO | I AM LAIN |

Full table with second quotes and palette hex values: [`docs/layers.md`](docs/layers.md) (Arabic).

---

## Keybindings

| Shortcut | Action |
|----------|--------|
| `Super+Alt+T` | Open the 13-layer picker |
| `Super+Alt+M` | Toggle Lain ambient music |
| `Super+Alt+N` | Play notify SFX |
| `Super+Alt+W` / `Super+Alt+Shift+W` | Next / previous wallpaper |
| `Super+Alt+C` | Toggle CRT scanline overlay |
| `Super+Alt+V` | Speak the active layer name |
| `Super+Alt+Shift+V` | Mute/unmute NAVI voices |
| `Super+Alt+Shift+T` | Random layer |
| `Super+Alt+G` / `Super+Alt+Shift+G` | Wired Console / Wired Ambient screensaver |
| `Super+Alt+P` | btop in Kitty (`kitty --class lain-console -e btop`) |
| `Super+Shift+N` | Run `lain-doctor` |
| `Super+L` / `Super+Alt+X` / power key | Lock screen (`lain-lock` / instant lock) |
| `Super+Alt+Escape` | Restart Serpantinum |
| `Super+Ctrl+Alt+C` | Reload Niri config |
| `Alt+Tab` / `Alt+Shift+Tab` | Recent-windows preview switcher |
| `Super+Alt+L` | Night light toggle |
| `Super+Alt+Shift+E` | Open the Dead Letter Office (`lain-letters`) in Kitty |
| `Super+Alt+Shift+L` | Silence everything (`lain-off`; reopen with `lain-on`) |
| `Super+Alt+B` | BitChord toggle |
| `Super+D` / `Super+H` | Launcher / Guide & Settings |
| `Super+Return` / `Super+F` / `Super+E` | Kitty / Firefox / Files |
| `Super+R` | Reload Serpantinum |
| `Super+Alt+Space` | Switch keyboard layout |

Hyprland muscle memory (`Super = Mod`) is preserved. Personal helper keybinds (`hypr-ocr`, `hypr-screen-record`, `study-mode`, …) are bound in `config/niri/config.kdl` as optional external helpers that are not shipped by this repo (no-op if not installed); `Super+Alt+B` runs BitChord only if `bitchord-desktop-revived` is installed.

---

## Commands

| Command | Purpose |
|---------|---------|
| `lain-theme status` / `list` | Active layer details / list all 13 |
| `lain-theme switch layer-NN` | Full switch: Niri, app configs, splash state, notification, voice (does not touch SDDM) |
| `lain-theme next` / `prev` / `random` | Quick switching |
| `lain-theme crt [on\|off\|toggle]` | Toggle CRT overlay |
| `lain-theme voice [on\|off\|toggle]` | Toggle NAVI voice cues |
| `lain-theme doctor` | Full self-check (same as `lain-doctor`) |
| `lain-voice say "text"` | Local Piper TTS with NAVI post-FX |
| `lain-voice list` / `layer` / `random` / `lock` / `unlock` | Voice cues |
| `lain-doctor` | Full check: state, Niri, shell, asset integrity, fonts, audio, wallpapers, app configs, SDDM, GRUB, version |
| `lain-splash` | Startup splash + synced voice (waits for PipeWire, then `present-day.wav`, then layer cue) |
| `lain-layers` | Launch layer picker directly |
| `lain-wired [--ambient]` | Open NAVI Wired Console or Wired Ambient screensaver |
| `lain-letters [next\|N\|list\|status\|manual]` | Dead Letter Office: one new letter per night, re-read, or the field manual |
| `lain-letters --voice` | Read the next letter aloud through NAVI (unless silenced by `lain-off`) |
| `lain-off` / `lain-on` / `lain-off --status` | Silence all Lain layers / restore / status |
| `lain-letters reply` | The correspondence notebook: optional question after every 4 letters; one line or leave blank |
| `lain-letters manual --blank` / `lain-blank-pages` | The manual's blank pages, one per week |
| `lain-lexicon` · `lain-errors` · `lain-second-desk` · `lain-house-rules` | Short daily serials: NAVI's Lexicon, Book of Errors, Second Desk, House Rules |
| `lain-unread` · `lain-repair-manual` · `lain-guestbook` · `lain-late-reply` | The Unread · Repair Manual (20 steps) · Guestbook · Late Reply |
| `lain-unplugged` · `lain-field-guide` · `lain-checklist` · `lain-quiet-hours` | The Unplugged · Field Guide to Common Machines · Caretaker's Checklist · Quiet Hours |
| `lain-switchboard` | Switchboard: one call per night; answer or let it ring |
| `lain-wrong-number [3 digits]` | Payphone with no outside line: 10 numbers |
| `lain-copies [copy\|N\|reset]` | One poem copied 15 times; each copy loses words |
| `lain-annex` | 1998 terminal with a fictional file tree (limited commands, not a real shell) |
| `lain-ghostwriter [--name NAME]` | NAVI writes a letter for you (9 pre-written letters; optional pseudonym) |
| `lain-copybook` | The Borrowed Line: NAVI copies an Arabic verse, one page per week |
| `lain-night-watch [tick\|tail N]` | Night Watch diary: one silent line at 03:17 if the machine is awake (timer; stopped by `lain-off`) |
| `lain-deadline [N\|list\|status]` | A Voice on the Dead Line: 8 local audio messages, audio only (Ctrl+C stops; `lain-off` silences it) |
| `lain-margins` · `lain-packing` · `lain-sounds` | The Margins of the manual · The Packing List from the old desk · Inventory of Small Sounds (10 nights each) |
| `lain-themes-build.py` / `lain-theme-apps.py <layer>` / `lain-wallpaper-pack.py` | Build/theming helper Python scripts in `~/.local/bin` (run via `python3 ~/.local/bin/<name>` if not in PATH) |
| `lain-layer-tag` · `lain-bitchord-theme` | Layer tag helper / BitChord theme generator (internal helpers; `lain_story.py` is the shared Annex 7 story library, `lain-tui.sh` is installer TUI functions) |
| `lain-lock [--static\|--reauth\|--freeze]` | Lock via Serpantinum IPC with swaylock fallback |
| `lain-wallpaper-rotate [--all] [list\|next\|prev\|set N\|hq-NN]` | Rotate/select HQ wallpapers (or all with `--all`) |
| `lain-sfx [name]` / `lain-music [toggle\|status]` | SFX library / ambient music service |
| `lain-welcome` | NAVI terminal dashboard |
| `lainymedo [status\|validate\|version]` | Branded Niri wrapper |
| `lain-grub-install [--dry-run\|--uninstall]` | Safely install/remove GRUB theme (backup, needs sudo) |
| `lain-sddm-install [--layer layer-NN\|--dry-run\|--uninstall]` | Install/remove self-contained SDDM theme (needs sudo) |
| `lain-voice-tts-install` | Install Piper TTS runtime + amy voice model |

Silent test switch:

```bash
LAIN_THEME_QUIET=1 lain-theme switch layer-07
```

---

## Installation

### Prerequisites

- **Niri 26.04+** on Wayland.
- **Quickshell** + the **Serpantinum** shell. This repo ships a modified Serpantinum overlay **with its base assets** (shaders, icon font, widgets, matugen templates, sounds, themes); it works on a fresh `~/.local/share/serpantinum` or over an existing install.
- Hard preflight tools: `python3`, `jq`, `ffmpeg`.
- Recommended/required for features: `quickshell`, `niri`, `pipewire`, `fc-cache`, `matugen`, `mpv`, `playerctl`, `wl-clipboard`, `cliphist`, `imagemagick`, `socat`, `rofi`, `notify-send`, `grim`, `wtype`, `kitty`, `firefox`, `nautilus`, `curl`, `python-pillow`, `python-yaml`.
- Optional apps with themed configs: `foot`, `alacritty`, `mako`, `dunst`, `btop`, `starship`, `yazi`, `lazygit`, `zathura`, `fastfetch`, Brave, Obsidian, Vesktop, BitChord Desktop; optional `swaylock` for the `lain-lock` fallback. Distro scripts in `distro/` and `install-deps.sh` install the package set per distro.

### Steps

```bash
git clone --depth 1 https://github.com/khedrwalady2468/lainymedo.git
cd lainymedo
./install.sh --dry-run        # preview real per-file counts
./install-deps.sh             # optional: distro packages + install
./install.sh --with-tts       # install + optional Piper TTS
```

`install.sh`:
1. Runs a dependency preflight before touching `$HOME` (`--force` to override, `--deps` to install packages).
2. Backs up conflicting files to `~/.lainymedo-backup-<timestamp>/` and records added/replaced paths in `~/.local/state/lainymedo/` for `--uninstall`.
3. Copies `share/lain-themes` → `~/.local/share/lain-themes`, `share/serpantinum` → `~/.local/share/serpantinum`, fonts → `~/.local/share/fonts/lain`, and the Wayland session file.
4. Copies scripts → `~/.local/bin`, chmod +x, and creates `serpantinum` / `serpantinumd` symlinks.
5. Copies `config/*` → `~/.config/*` and sets `~/.dmrc` to `Session=niri` according to your choice (interactive ask per conflicting config on a TTY; `--only=...`, `--skip-configs=...`, `--configs=ask|all|none`).
6. Rewrites `/home/devilman` paths to your `$HOME`, validates Niri before/after, refreshes the font cache.
7. Wallpaper rotation and ambient music services are **off by default** — opt in with `--with-wallpaper-rotation` / `--with-ambient`.

Options: `--dry-run`, `--only=share,scripts,config`, `--configs=ask|all|none`, `--skip-configs=list`, `--yes`, `--force`, `--deps`, `--no-services`, `--with-tts`, `--with-ambient`, `--with-wallpaper-rotation`, `--uninstall`, `--purge` (with `--uninstall`), plus TUI flags `--plain`, `--mute`, `--kitty`, `--no-kitty`.

Uninstall: `./install.sh --uninstall` restores backups and removes added files, and stops `lain-wallpaper-rotate.timer`, `lain-ambient.service` and `lain-night-watch.timer`. For safety it keeps runtime state in `~/.local/state/lainymedo/` and backups in `~/.lainymedo-backup-*/`. For a full cleanup add `--purge`: `./install.sh --uninstall --purge` deletes `~/.local/state/lainymedo/`, lainymedo files in `~/.local/state/serpantinum/` (`lain-layer`, `lain-splash.json`, `lain-greeting`, `lain-wallpaper-index.txt`), and all `~/.lainymedo-backup-*/`. It does **not** delete `~/.local/share/lain-voice/` or your own files/music. More detail in [`docs/install.md`](docs/install.md).

### Manual post-install steps

1. **Log out** and pick the **Niri / Lainymedo** session at the display manager.
2. **SDDM theme** (sudo — own `/usr/share/sddm/themes/lainymedo/` directory, never touches `ii-pixel`):
   ```bash
   lain-sddm-install --dry-run
   lain-sddm-install --layer layer-12
   # remove: lain-sddm-install --uninstall
   ```
   Re-run `lain-sddm-install` after a layer switch to update the login screen.
3. **GRUB theme** (sudo, backed up with `--dry-run`/`--uninstall`): `lain-grub-install --dry-run && lain-grub-install`.
4. **Brave theme**: `brave://extensions` → Developer mode → **Load unpacked** → `~/.local/share/lain-themes/brave-theme-current`.
5. **Obsidian** (opt-in): `lain-theme switch layer-NN --with-obsidian` (backs up `appearance.json` and appends the snippet without discarding your settings).
6. **Ambient music**: place the expected tracks in `~/.local/share/music/lain/` (not included for copyright reasons — see [`docs/music-tracks.txt`](docs/music-tracks.txt)):
   - `01. lain's Theme.mp3`
   - `04. Mist of a Different Dimension.mp3`
   - `12. lain's Theme (Reprise).mp3`
   - `lain-wired-loop.wav` (optional — the service prefers full mp3/flac/ogg/m4a/opus tracks and falls back to wav)
7. **Piper TTS** (unless `--with-tts`): `lain-voice-tts-install` creates a venv at `~/.local/share/lain-voice/venv`, installs pinned `piper-tts==1.9.3` from PyPI and downloads `en_US-amy-medium` from HuggingFace.
8. **Verify**:
   ```bash
   lain-doctor
   niri validate -c ~/.config/niri/config.kdl
   ```

---

## Repository layout

```text
lainymedo/
├── install.sh / install-deps.sh
├── distro/                     # Arch/Debian/Fedora/openSUSE/Void/Alpine/Gentoo/NixOS
├── README.md / README.en.md
├── LICENSE + LICENSE-MIT + LICENSE-AGPL-3.0
├── CREDITS.md / ASSETS.md
├── screenshots/
├── docs/                       # layers.md, ideas.md, install.md, music-tracks.txt
├── scripts/                    # lain-* commands + lainymedo
├── config/                     # niri, kitty, foot, alacritty, rofi, mako, dunst,
│                               # btop, yazi, lazygit, zathura, fish, gtk/qt,
│                               # vesktop, fastfetch, obsidian, serpantinum,
│                               # systemd/user, environment.d, dmrc
└── share/
    ├── fonts/lain/
    ├── wayland-sessions/lainymedo.desktop
    ├── lain-themes/            # layer-01..13, hq, grub,
    │                           # brave-theme-current, picker, splash,
    │                           # NaviWired, WiredAmbient, README
    └── serpantinum/            # modified Serpantinum overlay (AGPL-3.0):
                                # bin, src/quickshell, src/scripts,
                                # src/assets/{shaders,fonts,widgets,matugen,
                                # languages,themes,sounds}
```

---

## Notes

- **Fonts**: UI/terminal **Departure Mono**, headings **Pixelify Sans Bold**, labels **Silkscreen**; legacy `VT323` / `Share Tech Mono` are kept only as fallbacks.
- **Not included**: ambient music tracks (copyright), Piper runtime/model (run `lain-voice-tts-install` into a venv), build-only art inputs (`ref/`, `anime-stills/`), backups, and personal files/scripts.
- **Serpantinum shell**: `share/serpantinum/` is a full modified copy with required assets under AGPL-3.0-or-later (upstream commit `1fc3d845`, version `2.8.3-lainymedo.1`, `package-managed` marker so the updater does not offer incompatible upstream updates).
- **Sudo required**: SDDM (`/usr/share/sddm`) and GRUB (`/boot/grub`) are left untouched by `install.sh`; use `lain-sddm-install` and `lain-grub-install` (both support `--dry-run` / `--uninstall`).
- **Lock screen**: lock/unlock voice cues are wired in `Lock.qml`; the lock UI is a fast static redesign and `lain-lock` falls back to a layer-colored `swaylock` if the shell is not running. Test locking on your machine before relying on it.
- **Audio**: `present-day.wav` is an original 4.32s voice clip synthesized locally with Piper TTS (not an anime recording); the Lain SFX masters, 19 voice cues and distinct per-layer SFX are 48 kHz stereo, while some upstream Serpantinum WAVs keep their original rates. `lain-splash` waits up to 2s for the PipeWire default sink. See `ASSETS.md` for audio provenance.
- **Ambient music**: `lain-ambient-start` plays full OST tracks (mp3/flac/ogg/m4a/opus) from `~/.local/share/music/lain/` first and only falls back to WAV loops when none exist.

---

## Credits & License

Fan-made, non-commercial project. *Serial Experiments Lain* belongs to its rights holders. Wallpapers/stills come from the LainOS/Fauux/OmniDisplay community and are **not** MIT; fonts are under the SIL OFL. Original code/config/themes are MIT, while the modified Serpantinum shell under `share/serpantinum/` is **AGPL-3.0-or-later**. See [`LICENSE`](LICENSE), [`CREDITS.md`](CREDITS.md) and [`ASSETS.md`](ASSETS.md).
