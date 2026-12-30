# Lain themes — the 13 LAYER suites

The theme system behind lainymedo: 13 layer suites for **Niri + Serpantinum**, one per episode of *Serial Experiments Lain*. Each suite carries a palette, fonts, wallpapers, ambient music hooks, sounds, a lock screen, an SDDM page and its own application themes.

The base style is antique cyan over cream and dusty pink, with modern pixel fonts: **Pixelify Sans Bold** for headings, **Departure Mono** for body text and terminals, **Silkscreen Bold** for labels and badges. Art is pixel/HD anime stills collected from the LainOS, Fauux and OmniDisplay community, plus the curated `hq/` set. The build inputs (`anime-stills/`, `ref/`) are not committed. Rights are in `ASSETS.md`.

## Commands

| Command | What it does |
|---------|--------------|
| `lain-theme list` | All 13 layers with their main quote, `*` marking the active one |
| `lain-theme status` | Active layer: name, quote, palette, wallpaper, music |
| `lain-theme switch layer-07` | Apply the whole suite (colours, wallpapers, apps, state, sound) — SDDM untouched |
| `lain-theme next` / `prev` / `random` | Move between layers |
| `lain-theme picker` / `lain-layers` | Open the stacked layer picker (also `Super+Alt+T`) |
| `lain-theme fetch` | fastfetch in the active layer's identity |
| `lain-welcome` (or `lainwelcome` in fish) | NAVI dashboard with the quick commands |
| `lain-splash` | The "present day … present time" startup splash, then the layer cue |
| `lain-voice <cue>` | NAVI voices via Piper TTS: `layer`, `os-ready`, `lock`, `unlock`, `process-start`, `say "…"` |
| `lainymedo` | The Niri identity wrapper: `status`, `validate`, `version` |
| `lain-grub-install [--dry-run\|--uninstall]` | Install or remove the staged GRUB theme (backup, sudo) |
| `lain-sddm-install [--layer layer-NN\|--dry-run\|--uninstall]` | Install the SDDM theme into its own `/usr/share/sddm/themes/lainymedo/` (never touches `ii-pixel`, sudo) |
| `lain-doctor` or `lain-theme doctor` | Full check: state, Niri, Serpantinum, fonts, audio, wallpapers, app configs, SDDM, GRUB |
| `lain-theme crt on/off/toggle` | Turn the CRT overlay on or off immediately |
| `lain-theme voice on/off/toggle` | Mute or unmute NAVI voices immediately |
| `lain-voice say "text"` | Speak any sentence in the NAVI voice (local Piper TTS in `~/.local/share/lain-voice`) |

### Niri keybindings

- `Super+Alt+T` — layer picker (on every output at once)
- `Super+Alt+M` — toggle ambient music (mpv loop)
- `Super+Alt+N` — play the active layer's notification sound
- `Super+Alt+W` / `Super+Alt+Shift+W` — next / previous wallpaper
  (automatic rotation every 15 minutes is opt-in: `--with-wallpaper-rotation` or `systemctl --user enable --now lain-wallpaper-rotate.timer`)
- `Super+Alt+C` — toggle the CRT scanline overlay
- `Super+Alt+V` — speak the active layer name
- `Super+Alt+Shift+V` — mute or unmute NAVI voices

### Picker keys

- `↑` `↓` `←` `→` or the mouse wheel — move
- `Enter` or double-click — apply the highlighted layer
- `Esc` — leave without changing anything
- Hovering or clicking the left list selects a layer too

### Extra fish commands

Auto-loaded from `conf.d/lain-effects.fish`: `lainfetch` · `lainlayers` · `lainlayer` · `lainquotes` · `lainboot` · `lainrain` · `lainwave` · `laintravel` · `lainaqua` · `lainwelcome` · `fish_greeting` (shows the active layer and its quote in every new terminal).

## Layer structure

```text
~/.local/share/lain-themes/
├── layers.json              # index of the 13 layers (preview, accent, quotes…)
├── LayerPicker.qml          # the layer picker (Quickshell)
├── PresentDaySplash.qml     # the startup splash (Quickshell)
├── layer-01 … layer-13/
│   ├── theme.json           # label, palette, Niri colours, SDDM, music, quotes…
│   ├── sddm-Main.qml        # self-contained SDDM template for this layer
│   ├── wallpapers/
│   │   ├── layer-XX-01-1920x1080.png   # desktop wallpaper, text printed on the art
│   │   ├── layer-XX-01-1600x900.png
│   │   ├── layer-XX-02-1920x1080.png
│   │   ├── layer-XX-02-1600x900.png
│   │   ├── art-1920x1080.png           # clean art, no text (splash and picker)
│   │   └── art-1600x900.png
│   └── apps/                # saved copies of the application themes for this layer
└── brave-theme-current/     # Brave theme extension (MV3), rewritten on every switch
```

## What `lain-theme switch` changes

- **Serpantinum**: `settings.json` — preset, colours, Departure Mono, zero corner radius, 90% opacity with blur, the `lainTheme` lock screen, the `crt` and `voice` keys, the layer's notification sound, the wallpaper directory.
- **The shell skin itself**:
  - Top, side and bottom bars with NAVI rails and corner ticks, in the Lain fonts.
  - A `L//12  LANDSCAPE` bar face (`bar/faces/lain/LainFace.qml`) that opens the Lain tab.
  - A **Lain** tab in Settings: CRT and voice toggles, the 13 layers, random/next/prev/reload, and diagnostics that run `lain-theme status`.
  - A global CRT overlay (`LainCrt.qml`): scanlines plus vignette on every output, controlled by `lainTheme.crt`.
  - Launcher, dock, sidebar, popups, notifications, OSD, system panel and lock screen all framed in `lainBlue` with square corners.
  - Every QML font unified on `ThemeBackend.fontFamily` / `iconFont` instead of Iosevka or JetBrains.
- **Niri**: background, focus ring, tab indicator and overview inside `// LAIN:*` blocks, validated with `niri validate` before replacement, then `load-config-file`.
- **Matugen**: updates `~/.config/kitty/colors.conf`, `cava` and `fastfetch` (template at `templates/fastfetch.jsonc.template`).
- **Terminals**: kitty (Departure Mono 15, 0.82 opacity with blur, scanlines, beam cursor with a trail, NAVI powerline tabs), Alacritty (Departure Mono 14), foot (Departure Mono 13).
- **Applications**: btop, zathura, rofi (Departure Mono 12), mako (12), dunst (11), yazi, lazygit, starship (NAVI prompt with an `L01`…`L13` badge), Vesktop/Vencord QuickCSS (plus Discord fonts), Obsidian snippet (colours and fonts, enabled automatically in `appearance.json`), Qt5/Qt6 colour scheme (Departure Mono 12), GTK3/GTK4 (`gtk.css`, `colors.css`, Departure Mono 12, Bibata cursor).
- **fish**: `conf.d/lain-colors.fish` (syntax colours) plus the `lain-colors` command and the greeting file `~/.local/state/serpantinum/lain-greeting`.
- **Brave**: `brave-theme-current/manifest.json` (load it once as an unpacked extension).
- **SDDM**: installed separately by `lain-sddm-install` into `/usr/share/sddm/themes/lainymedo/` with its own fonts and background; `ii-pixel` is never touched. Fonts are loaded through `FontLoader` in the theme, so nothing needs installing system-wide.
- **GRUB**: `grub/lainymedo` is rewritten with the layer's background and quote; the system install is `lain-grub-install` (sudo).
- **Display, sound, wallpaper**: wallpapers on every output (`lain-wallpaper-rotate set 1`), `lain-ambient.service` restarted if it is enabled, the notification sound played, then Serpantinum reloaded in the background with a `notify-send` notification.
- **State files** in `~/.local/state/serpantinum/`:
  - `lain-layer` — active layer id
  - `lain-splash.json` — splash description (art background, label, quote, colours)
  - `lain-greeting` — the fish greeting lines
  - `lain-wallpaper-index.txt` — current wallpaper number

## One-time manual setup

- **Brave**: open `brave://extensions` → Developer mode → Load unpacked → pick `~/.local/share/lain-themes/brave-theme-current`. After that every `lain-theme switch` recolours the extension; you may need to reload the extension or the browser.
- **Fonts**: in `~/.local/share/fonts/lain/` (`PixelifySans-Bold.ttf`, `DepartureMono-Regular.otf`, `Silkscreen-Bold.ttf`, `Silkscreen-Regular.ttf`), with copies in the shell's `src/assets/fonts/`. SDDM loads them through `FontLoader` inside its `Main.qml`, so there is no system font install and no sudo. VT323 and Share Tech Mono remain as legacy fallbacks.
- **Cursor**: `Bibata-Modern-Ice` at size 24, set in Niri and the GTK settings.
- **Layers 02–06 and 08**: there are no original episode stills for them in `anime-stills/`, so the builder uses stand-ins from the same collection. The look stays consistent.
- **HQ wallpapers**: `hq/` holds 22 wallpapers in both resolutions from LainOS, Fauux and OmniDisplay; `lain-wallpaper-rotate` mixes them with the layer wallpapers.
- **GRUB**: never installed automatically. The theme is staged in `grub/lainymedo` and installed with `lain-grub-install`.
- **Quick test without sound**: `LAIN_THEME_QUIET=1 lain-theme switch layer-NN` switches the layer and reloads the shell without notifications, sounds or a music restart.
- **Lock sounds**: `lain-voice lock` on lock and `unlock` on unlock are wired inside `Lock.qml`, and respect the `lainTheme.voice` key.
- **lainymedo**: still runs Niri 26.04 itself (`.dmrc` keeps `Session=niri`); the wrapper adds the `LAIN_DESKTOP=lainymedo` identity and the session file in `~/.local/share/wayland-sessions/lainymedo.desktop`.

## Rebuilding

```bash
~/.local/bin/lain-themes-build.py        # all 13 layers, wallpapers, SDDM templates, layers.json
~/.local/bin/lain-theme switch layer-01  # apply the suite after editing
~/.local/bin/lain-theme-apps.py layer-01 # regenerate only the application themes
```

`lain-themes-build.py` also produces `art-1920x1080.png` and `art-1600x900.png` (clean art with no text) for the picker and the splash, while the desktop wallpapers keep their printed title, quote and `CLOSE THE WORLD, OPEN THE NEXT`.

## Known caveats

- `quickshell.log` can contain warnings from upstream Serpantinum modules (MprisController, `art_fetch.sh` with large base64 images). They are unrelated to the Lain themes.
- Some GTK applications that ignore the current colour scheme may need dark mode enabled or a restart after a switch. Serpantinum reloads itself.
- Desktop notifications come from Serpantinum; the mako and dunst configs are kept current for standalone use.

## Recent work (2026-12-30)

- New fonts across the whole UI, the terminals, SDDM and the picker: Pixelify Sans Bold, Departure Mono, Silkscreen Bold.
- Real startup sound: `present-day.wav` cut from the episode, played with the splash, then the current layer's cue. 19 sound files in `assets/sounds/lain/voice/` (13 layers plus 6 system cues) driven by `lain-voice` and wired to the splash and to layer switches.
- Full Serpantinum skin: TopBar, SideBar, Launcher, Dock, Guide, Notifications, OSD, SystemPanel, LockScreen, plus the `L//12` bar face, the Lain tab and the CRT overlay.
- `lain-theme-apps.py` now sets Alacritty, Obsidian and Vesktop as well as the fonts.
- 22 HQ wallpapers in `hq/`, a staged GRUB theme, and `lainymedo`.
- `lain-doctor` reports 66 checks (all OK apart from the GRUB sudo warning on a machine where GRUB is not installed).
- All 13 layer switches plus a clean shell reload were exercised, 14 reloads with no QML errors, together with the picker (open, screenshot, Esc), the splash (voice timing: present-day then the layer cue), wallpaper rotation, lainfetch, lain-welcome, and the terminals and applications.
- Added the `Super+Alt+C`, `Super+Alt+V` and `Super+Alt+Shift+V` bindings, the `crt` and `voice` commands, `LAIN_THEME_QUIET=1`, and moved Piper TTS to `~/.local/share/lain-voice`.

## Inspiration

Built in the spirit of [The-LainOS-Project](https://github.com/The-LainOS-Project) — the welcome-program idea from `LainOS-welcome` and the `PROTOCOL 7` naming — reworked from scratch for Niri, Serpantinum and 13 layers of the anime.
