# share/ — the payload

Everything in here is copied into `~/.local/share` by `install.sh`. Nothing in this directory is read from the repository at runtime.

| Directory | Installed to | What it is |
|-----------|--------------|------------|
| `lain-themes/` | `~/.local/share/lain-themes/` | The 13 layer suites, `hq/` wallpapers, `grub/` theme, `LayerPicker.qml`, `PresentDaySplash.qml`, `layers.json`, the Brave theme and the Obsidian snippet |
| `serpantinum/` | `~/.local/share/serpantinum/` | A modified copy of the Serpantinum shell with the assets it needs — **AGPL-3.0-or-later**, see [serpantinum/UPSTREAM.md](serpantinum/UPSTREAM.md) |
| `fonts/lain/` | `~/.local/share/fonts/lain/` | Departure Mono, Pixelify Sans Bold, Silkscreen, plus the legacy VT323 and Share Tech Mono fallbacks and their licences |
| `wayland-sessions/` | `~/.local/share/wayland-sessions/` | `lainymedo.desktop`, the session entry the display manager lists |

Only those four subdirectories are copied. A file placed directly in `share/` — including this one — stays in the repository and never reaches `$HOME`.

## What is deliberately not here

- **Music.** The ambient tracks are copyrighted; `theme.json` names the files it expects and `docs/music-tracks.txt` lists them. Put your own copies in `~/.local/share/music/lain/`.
- **The Piper voice model.** `lain-voice-tts-install` downloads it into a venv under `~/.local/share/lain-voice/`.
- **Build inputs.** `lain-themes/ref/` and `lain-themes/anime-stills/` are ignored by git; the wallpapers they produce are committed instead.

## Licence

`lain-themes/`, `fonts/lain/` (as OFL allows) and `wayland-sessions/` follow the project licence, MIT, except the art inside the layer directories, which keeps its own provenance — see [../ASSETS.md](../ASSETS.md) and [../CREDITS.md](../CREDITS.md). `serpantinum/` is AGPL-3.0-or-later and stays that way.
