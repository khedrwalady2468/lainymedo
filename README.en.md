# lainymedo

> **Serial Experiments Lain × Niri + Serpantinum**
> *Present day, present time.*

A complete Lain-themed Wayland desktop built on **Niri 26.04** and the **Serpantinum (Quickshell)** shell: 13 episode **LAYER** theme suites — each with its own palette, fonts, wallpapers, SDDM theme, lock quote, music, SFX and per-app themes — plus a CRT overlay, NAVI voice cues, a Present Day splash, a stacked Layer picker, and theming for terminals, GTK/Qt, editors and chat apps.

<p align="center">
  <img src="screenshots/desktop.png" alt="lainymedo desktop — Layer:12 LANDSCAPE" width="900">
</p>

<table>
  <tr>
    <td width="50%"><img src="screenshots/lain-guide.png" alt="LAIN OS settings tab"></td>
    <td width="50%"><img src="screenshots/layer-picker.png" alt="13 Layer picker"></td>
  </tr>
  <tr>
    <td align="center"><sub>LAIN OS tab inside Settings</sub></td>
    <td align="center"><sub>The 13 LAYER picker</sub></td>
  </tr>
</table>

<p align="center">
  <img src="screenshots/splash.png" alt="Present Day splash" width="700">
  <br><sub>Startup splash: <code>present day, present time</code> voice cue, then the active layer cue</sub>
</p>

---

## Features

- **13 LAYER suites**: antique cyan/blue palette with cream/pink accents, pixel fonts, 1920×1080 + 1600×900 wallpapers, per-layer SDDM theme, lock quote, SFX, ambient music and app themes.
- **lainymedo identity**: branded Niri wrapper (`lainymedo`), Wayland session file, `LAIN_DESKTOP` / `LAIN_SHELL` / `LAIN_THEME_DIR` environment, custom config header; `.dmrc` stays `Session=niri` so the session always launches.
- **Lain-skinned Serpantinum shell**: TopBar, SideBar, Launcher, Dock, OSD, System Panel, Notifications, Lock Screen and Guide Popup restyled with accents, rails, corner ticks and the active layer palette; a new **LAIN OS** tab in Settings with the 13 layers, CRT/Voice toggles and diagnostics; a responsive `L//NN` **Lain Face** in the bar.
- **CRT overlay**: per-output scanlines + vignette (`LainCrt.qml`), toggle live.
- **NAVI voices & SFX**: `present-day.wav` + 19 Piper-generated voice cues (13 layer names + `os-ready`, `process-start`, `process-ready`, `lock`, `unlock`, `layer-changed`), per-layer click/notify SFX, and `lain-voice say "any text"` local TTS.
- **Layer picker** (`Super+Alt+T`): stacked anime-style selector, keyboard driven, `Esc` to close.
- **Wallpapers**: 2 per layer + 22 curated HQ wallpapers in `hq/` (each in both resolutions), auto-rotating every 15 minutes via a user timer.
- **SDDM + GRUB**: per-layer SDDM theme updated on every switch; staged `grub/lainymedo` theme with `lain-grub-install`.
- **Per-app theming**: Brave (extension manifest), GTK 3/4, Qt5/Qt6, btop, Zathura, Rofi, Mako, Dunst, Yazi, Lazygit, Starship, Alacritty, Kitty, Foot, Vesktop/Vencord QuickCSS, Obsidian snippet, Fastfetch, fish — all using **Departure Mono / Pixelify Sans / Silkscreen**.
- **Maintenance tools**: `lain-doctor` (66+ checks), `lain-theme crt|voice|status|doctor`, silent test switches via `LAIN_THEME_QUIET=1`.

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
| `Super+Alt+L` | Night light toggle |
| `Super+Alt+B` | BitChord toggle |
| `Super+D` / `Super+H` | Launcher / Guide & Settings |
| `Super+Return` / `Super+F` / `Super+E` | Kitty / Firefox / Files |
| `Super+R` | Reload Serpantinum |
| `Super+Alt+Space` | Switch keyboard layout |

Hyprland muscle memory (`Super = Mod`) is preserved. Some entries in `config/niri/config.kdl` call personal helper scripts (`hypr-ocr`, `hypr-screen-record`, `study-mode`, `bitchord-desktop-revived`, …) that are not part of this repo — adapt or remove them.

---

## Commands

| Command | Purpose |
|---------|---------|
| `lain-theme status` / `list` | Active layer details / list all 13 |
| `lain-theme switch layer-NN` | Full switch: Niri, SDDM, app configs, splash state, GRUB stage, notification, voice |
| `lain-theme next` / `prev` / `random` | Quick switching |
| `lain-theme crt [on\|off\|toggle]` | Toggle CRT overlay |
| `lain-theme voice [on\|off\|toggle]` | Toggle NAVI voice cues |
| `lain-theme doctor` | Full self-check (same as `lain-doctor`) |
| `lain-voice say "text"` | Local Piper TTS with NAVI post-FX |
| `lain-voice list` / `layer` / `random` / `lock` / `unlock` | Voice cues |
| `lain-doctor` | 66+ checks: state, Niri, shell, fonts, audio, wallpapers, app configs, SDDM, GRUB |
| `lain-splash` | Startup splash + synced voice |
| `lain-layers` | Launch layer picker directly |
| `lain-wallpaper-rotate [list\|next\|prev\|set N]` | Rotate/select layer + HQ wallpapers |
| `lain-sfx [name]` / `lain-music [toggle\|status]` | SFX library / ambient music service |
| `lain-welcome` | NAVI terminal dashboard |
| `lainymedo [status\|validate\|version]` | Branded Niri wrapper |
| `lain-grub-install` | Install staged GRUB theme (needs sudo) |
| `lain-voice-tts-install` | Install Piper TTS runtime + amy voice model |

Silent test switch:

```bash
LAIN_THEME_QUIET=1 lain-theme switch layer-07
```

---

## Installation

### Prerequisites

- **Niri 26.04+** on Wayland.
- **Serpantinum (Quickshell)** installed at `~/.local/share/serpantinum` — this repo is an overlay carrying the modified shell and Lain assets on top of the base installation.
- Core packages: `quickshell`, `pipewire`, `ffmpeg`, `jq`, `python3`, `python-pillow`, `python-yaml`, `grim`, `wtype`, `notify-send` (libnotify), `fontconfig`.
- Optional apps with themed configs: `kitty`, `foot`, `alacritty`, `rofi`, `mako`, `btop`, `starship`, `yazi`, `lazygit`, `zathura`, `fastfetch`, `mpv`.
- Optional: SDDM with the `ii-pixel` theme, GRUB, Brave, Obsidian, Vesktop.

### Steps

```bash
git clone https://github.com/khedrwalady2468/lainymedo.git
cd lainymedo
./install.sh --dry-run        # preview first
./install.sh --with-tts       # install + optional Piper TTS
```

`install.sh`:
1. Backs up overwritten files to `~/.lainymedo-backup-<timestamp>/`.
2. Copies `share/lain-themes` → `~/.local/share/lain-themes`, `share/serpantinum` over `~/.local/share/serpantinum`, fonts → `~/.local/share/fonts/lain`, and the Wayland session file.
3. Copies scripts → `~/.local/bin`, chmod +x, and creates `serpantinum` / `serpantinumd` symlinks.
4. Copies `config/*` → `~/.config/*` and sets `~/.dmrc` to `Session=niri`.
5. Rewrites `/home/devilman` paths to your `$HOME`, refreshes the font cache, enables `lain-wallpaper-rotate.timer` and `lain-ambient.service`.

Options: `--dry-run`, `--no-services`, `--with-tts`.

### Manual post-install steps

1. **Log out** and pick the **Niri / Lainymedo** session at the display manager.
2. **SDDM theme** (sudo):
   ```bash
   sudo cp ~/.local/share/lain-themes/layer-12/sddm-Main.qml \
     /usr/share/sddm/themes/ii-pixel/Main.qml
   ```
   Later `lain-theme switch` updates the installed copy automatically if writable.
3. **GRUB theme** (sudo): `lain-grub-install`.
4. **Brave theme**: `brave://extensions` → Developer mode → **Load unpacked** → `~/.local/share/lain-themes/brave-theme-current`.
5. **Obsidian**: copy `~/.config/obsidian/lain-theme.css` to `<vault>/.obsidian/snippets/lain-theme.css` and enable it in Appearance.
6. **Ambient music**: place the expected tracks in `~/.local/share/music/lain/` (not included for copyright reasons — see [`docs/music-tracks.txt`](docs/music-tracks.txt)):
   - `01. lain's Theme.mp3`
   - `04. Mist of a Different Dimension.mp3`
   - `12. lain's Theme (Reprise).mp3`
   - `lain-wired-loop.wav`
7. **Piper TTS** (unless `--with-tts`): `lain-voice-tts-install` downloads `piper-tts` (PyPI) and `en_US-amy-medium` (HuggingFace) into `~/.local/share/lain-voice`.
8. **Verify**:
   ```bash
   lain-doctor
   niri validate -c ~/.config/niri/config.kdl
   ```

---

## Repository layout

```text
lainymedo/
├── install.sh
├── README.md / README.en.md
├── LICENSE / CREDITS.md
├── screenshots/
├── docs/                       # layers.md, music-tracks.txt
├── scripts/                    # lain-* commands + lainymedo
├── config/                     # niri, kitty, foot, alacritty, rofi, mako, dunst,
│                               # btop, yazi, lazygit, zathura, fish, gtk/qt,
│                               # vesktop, fastfetch, obsidian, serpantinum,
│                               # systemd/user, environment.d, dmrc
└── share/
    ├── fonts/lain/
    ├── wayland-sessions/lainymedo.desktop
    ├── lain-themes/            # layer-01..13, hq, grub, anime-stills, ref,
    │                           # brave-theme-current, picker, splash, README
    └── serpantinum/            # bin, src/quickshell, src/scripts,
                                # src/assets/{languages,themes/Lain*,lain,
                                # sounds/lain,fonts}
```

---

## Notes

- **Fonts**: UI/terminal **Departure Mono**, headings **Pixelify Sans Bold**, labels **Silkscreen**; legacy `VT323` / `Share Tech Mono` are kept only as fallbacks.
- **Not included**: ambient music tracks (copyright), Piper runtime/model (run `lain-voice-tts-install`), backups, and personal files/scripts.
- **Sudo required**: SDDM (`/usr/share/sddm`) and GRUB (`/boot/grub`) are left untouched by `install.sh`; use the commands above.
- **Lock screen**: lock/unlock voice cues are wired in `Lock.qml`; test locking on your machine before relying on it.

---

## Credits & License

Fan-made, non-commercial project. *Serial Experiments Lain* belongs to its rights holders. Wallpapers/stills come from the LainOS/Fauux community; fonts are under the SIL OFL. See [`CREDITS.md`](CREDITS.md) for details. Code and configuration are released under the MIT License ([`LICENSE`](LICENSE)).
