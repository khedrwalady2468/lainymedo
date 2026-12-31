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
  and are **not** covered by the MIT license. The newest HQ entries
  (`hq-23`..`hq-27`, 1920×1080 + 1600×900) are crops/resizes of Fauux and
  LainOS reference art, credited in `share/lain-themes/hq/index.json`.
- Build inputs that were only used to generate the shipped wallpapers
  (`share/lain-themes/ref/`, `share/lain-themes/anime-stills/`) are excluded
  from the repository (see `.gitignore`) so unmodified third-party downloads
  are not redistributed.
- If you own a piece of art included here and want it credited or removed,
  please open an issue and it will be handled promptly.
- Layer themes 02–06 and 08 use the curated HQ pixel-art pack as fallback where
  no episode-specific still was available.

## Original fiction (lainymedo)

`share/lain-themes/story/` (Dead Letter Office `week-01.json` … `week-04.json` and `manual.md`) is original text written for lainymedo on 2026-12-31. It is not copied from Serial Experiments Lain, its scripts, or any other work; NAVI-07X, Annex 7, S. and the letters are original characters. The single Arabic verse quoted in `docs/ideas.md` is from Elia Abu Madi's public-domain poem «جئت لا أعلم من أين».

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

- `present-day.wav` is an original 4.32s voice clip synthesized locally with
  Piper TTS (the words "present day" then "present time" at 2.72s) and ffmpeg;
  no audio is cut from *Serial Experiments Lain*. MIT-licensed like the rest
  of the original assets.
- The voice cues under `share/serpantinum/src/assets/sounds/lain/voice/` are
  generated locally with Piper TTS and ffmpeg/sox post-processing.
- Root UI SFX masters (`click.wav`, `notify.wav`, `denied.wav`, `startup.wav`,
  `welcome.wav`) are 48 kHz stereo PCM. Each of the 13 layers has its own
  distinct `click.wav` and `notify.wav` variation (derived from the masters
  with a per-layer pitch/tempo shift, generated locally with ffmpeg), so the
  layers do not share identical notification/click sounds. The Serpantinum UI
  sound slots (`network/`, `notifications/`, `reusables/`, `start/`, `system/`)
  map to these Lain SFX.
- 17 upstream WAV files under `share/serpantinum/src/assets/sounds/` outside
  `sounds/lain/` keep their original sample rates (44.1 kHz, 22.05 kHz,
  11.025 kHz) and are not part of the Lain SFX set.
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
template is rewritten and self-contained: it uses its own layout code (Copland
OS v1.3.0), relative background, `scanlines.png` and bundled Lain fonts, and
does not copy or require the `ii-pixel` assets/GIFs/audio.

## License of this file

This attribution document is part of the MIT-licensed documentation, but the
third-party works it describes remain under their respective licenses.
