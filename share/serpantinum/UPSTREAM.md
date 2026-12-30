# Serpantinum upstream

This directory contains a modified copy of the **Serpantinum** shell
(https://github.com/ilyamiro/serpantinum), licensed under **AGPL-3.0**
(see `LICENSE.md` in this directory and `LICENSE-AGPL-3.0` at the repo root).

- Upstream commit: `1fc3d8456e888e6c2cb1bf02647c4e6905cfabec` (2026-12-29)
- Upstream version at import: `2.8.3`
- Fork version marker: `version.txt` = `2.8.3-lainymedo.1`
- The `package-managed` marker makes Serpantinum's own updater skip
  checking upstream for updates (upstream updates are not drop-in compatible
  with the Lain patches).

## Modifications (AGPL-3.0 §5 notice)

The following files differ from upstream (all changes are also present in
the public repository this directory ships in):

- `src/quickshell/**`: Lain-themed QML additions and modifications
  (`lain/` tab, `LainCrt.qml`, Lain bar face, modified Guide/Launcher/Dock/
  Notifications/System Panel/Lock/Lock screen/ThemeBackend/Settings, square
  corners, Lain fonts and colors, additional settings keys under
  `lainTheme`).
- `src/scripts/**`: paths/keys adjusted for the Lain overlay and
  `package-managed` support in `updater.py`.
- `src/assets/fonts/`: Lain fonts (Pixelify Sans Bold, Departure Mono,
  Silkscreen Bold) added next to the upstream icon font.
- `src/assets/lain/`, `src/assets/sounds/lain/`: Lain CRT scanline texture,
  generated Lain SFX and voice cues.
- `src/assets/sounds/start/background.wav`: downsampled to 11 kHz mono PCM
  to keep the repository size reasonable (same sound, lower fidelity).
- `src/assets/themes/`: all upstream themes plus 13 generated `Lain LNN ...`
  presets.

Source for the complete corresponding modified version is this repository.
