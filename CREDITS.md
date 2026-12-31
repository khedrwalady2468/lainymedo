# Credits & Third-Party Rights

**lainymedo** is a fan-made, non-commercial desktop customization project.

## Serial Experiments Lain

- *Serial Experiments Lain* © Chiaki J. Konaka, Yoshitoshi ABe, Pioneer LDC / NBCUniversal Entertainment Japan and respective rights holders.
- Quotes, episode titles and character references are used for non-commercial fan theming only.
- Wallpapers, stills and reference art were collected from the Lain community (LainOS, Fauux, OmniDisplay and public fan archives). HQ entries `hq-23`..`hq-27` are derived from Fauux / LainOS reference images (see `share/lain-themes/hq/index.json`). If you own a piece of art and want it credited or removed, please open an issue.

## Fonts (SIL Open Font License 1.1)

| Font | Source |
|------|--------|
| Departure Mono | https://departuremono.com/ |
| Pixelify Sans | https://fonts.google.com/specimen/Pixelify+Sans |
| Silkscreen | https://fonts.google.com/specimen/Silkscreen |
| VT323 (legacy fallback) | https://fonts.google.com/specimen/VT323 |
| Share Tech Mono (legacy fallback) | https://fonts.google.com/specimen/Share+Tech+Mono |

## Software

- **Niri** — https://github.com/YaLTeR/niri (MIT / LGPL components)
- **Quickshell** — https://quickshell.outfoxxed.me/
- **Serpantinum shell** — https://github.com/ilyamiro/serpantinum — **AGPL-3.0-or-later**. `share/serpantinum/` is a modified copy of the shell (upstream commit `1fc3d8456e888e6c2cb1bf02647c4e6905cfabec`, version `2.8.3`) including its base assets; see `share/serpantinum/UPSTREAM.md` and `share/serpantinum/LICENSE.md`. Modification notice under AGPL-3.0 §5 is recorded there.
- **SDDM Lain-wired theme (`ii-pixel`)** — original design by Andrés "mixedCase" Rodríguez and Gagandeep "lll2yu" Singh, CC-BY-SA 4.0, v0.9.1: https://gitlab.com/mixedCase/sddm-lain-wired-theme and https://github.com/lll2yu/sddm-lain-wired-theme. The shipped `scripts/lain-sddm-template.qml` (Copland OS v1.3.0) was inspired by its layout, rewritten and made self-contained (no `ii-pixel` code/assets/GIFs/audio are copied); installed separately into `/usr/share/sddm/themes/lainymedo/`.
- **Piper TTS** — https://github.com/OHF-Voice/piper1-gpl ; `en_US-amy-medium` voice model from https://huggingface.co/rhasspy/piper-voices (not bundled; installed by `lain-voice-tts-install`).
- **Kitty, Foot, Alacritty, Rofi, Mako, Dunst, btop, Starship, Yazi, Lazygit, Zathura, Fastfetch, Brave, Obsidian, Vesktop/Vencord** — configuration files only; the applications belong to their respective authors.

## Audio in this repo

- `share/serpantinum/src/assets/sounds/lain/`: 19 generated voice cues (Piper TTS + ffmpeg post-processing), original `present-day.wav` generated locally with Piper TTS, and remastered 48 kHz stereo UI SFX masters (`click.wav`, `notify.wav`, `denied.wav`, `startup.wav`, `welcome.wav`) with distinct per-layer variations and Serpantinum UI-slot mappings.
- All audio under `share/serpantinum/src/assets/sounds/lain/` is original/local; **no** audio clip is cut from *Serial Experiments Lain*. Some upstream Serpantinum WAVs outside `sounds/lain/` belong to that upstream project (AGPL-3.0-or-later) and keep their original rates.
- Ambient OST tracks referenced in `theme.json` / `docs/music-tracks.txt` are **not** included.

## License

- Original scripts, configuration, docs and theme definitions: **MIT** (`LICENSE`, `LICENSE-MIT`).
- `share/serpantinum/` (Serpantinum-derived shell): **AGPL-3.0-or-later** (`LICENSE-AGPL-3.0`, `share/serpantinum/LICENSE.md`, `share/serpantinum/UPSTREAM.md`).
- Fonts: SIL OFL 1.1 (license texts shipped next to the fonts).
- Fan-collected art, quotes and screenshots: **not MIT**; see `ASSETS.md` for attribution and removal requests.
