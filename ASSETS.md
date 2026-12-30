# Third-Party Art & Asset Attribution

The MIT license in this repository covers **original lainymedo code, configuration
and theme definitions only** (see `LICENSE` and `LICENSE-MIT`). It does **not**
grant rights to third-party art, fonts, or the Serpantinum-derived shell.

## Serial Experiments Lain art

- *Serial Experiments Lain* © Chiaki J. Konaka, Yoshitoshi ABe, Pioneer LDC /
  NBCUniversal Entertainment Japan and respective rights holders.
- Pixel-art wallpapers, stills and reference images in `share/lain-themes/`
  (layers, `hq/`, `grub/`, `brave-theme-current/`, screenshots) were collected
  from public fan archives and community projects, including **LainOS**,
  **Fauux** and **OmniDisplay**. They are used non-commercially for fan theming
  and are **not** covered by the MIT license.
- Build inputs that were only used to generate the shipped wallpapers
  (`share/lain-themes/ref/`, `share/lain-themes/anime-stills/`) are excluded
  from the repository (see `.gitignore`) so unmodified third-party downloads
  are not redistributed.
- If you own a piece of art included here and want it credited or removed,
  please open an issue and it will be handled promptly.
- Layer themes 02–06 and 08 use the curated HQ pixel-art pack as fallback where
  no episode-specific still was available.

## Fonts

All bundled fonts remain under the **SIL Open Font License 1.1**; the OFL text
is included next to the font files:

- `share/fonts/lain/licenses/OFL-PixelifySans.txt`
- `share/fonts/lain/licenses/OFL-Silkscreen.txt`
- `share/fonts/lain/licenses/OFL-VT323.txt`
- `share/fonts/lain/licenses/OFL-ShareTechMono.txt`
- `share/fonts/lain/licenses/OFL-DepartureMono.txt`
- `share/fonts/lain/licenses/MIT-DepartureMono.txt` (if present)
- `share/serpantinum/src/assets/fonts/OFL-{PixelifySans,Silkscreen,DepartureMono,NerdFonts}.txt`

Nerd Fonts symbols (`SymbolsNerdFontMono-Regular.ttf`) are MIT-licensed by
Ryan L McIntyre / Nerd Fonts.

## Audio

- Voice cues under `share/serpantinum/src/assets/sounds/lain/` are generated
  locally with Piper TTS and ffmpeg/sox post-processing.
- Per-layer click/notify SFX are procedurally synthesized.
- Ambient OST tracks referenced in `theme.json` / `docs/music-tracks.txt` are
  **not** shipped (copyright); users supply their own files.

## Serpantinum shell

`share/serpantinum/` contains a modified copy of
[ilyamiro/serpantinum](https://github.com/ilyamiro/serpantinum) (upstream
commit `1fc3d8456e888e6c2cb1bf02647c4e6905cfabec`), licensed under
**AGPL-3.0-or-later**. See `LICENSE-AGPL-3.0`,
`share/serpantinum/LICENSE.md` and `share/serpantinum/UPSTREAM.md`.

## SDDM theme

The SDDM login template in `scripts/lain-sddm-template.qml` was inspired by the
layout ideas of the Lain-wired SDDM theme (`ii-pixel`) by **Andrés "mixedCase"
Rodríguez** and **Gagandeep "lll2yu" Singh** (CC-BY-SA 4.0,
<https://gitlab.com/mixedCase/sddm-lain-wired-theme>,
<https://github.com/lll2yu/sddm-lain-wired-theme>, v0.9.1). The shipped
template is rewritten and self-contained: it uses its own layout code,
relative background and bundled Lain fonts, and does not copy or require the
`ii-pixel` assets/GIFs/audio.

## License of this file

This attribution document is part of the MIT-licensed documentation, but the
third-party works it describes remain under their respective licenses.
