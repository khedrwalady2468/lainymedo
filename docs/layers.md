# The 13 LAYERs

Each layer is a complete theme suite: palette, fonts, wallpapers, SDDM template, lock quote, music hooks, SFX and per-app themes. Switching layers applies all of it at once; the SDDM login theme is installed separately with `lain-sddm-install`.

| # | Layer | Quote | Second quote | Blue | Pink | Yellow | Green |
|---|-------|-------|--------------|------|------|--------|-------|
| 1 | Layer:01 WEIRD | I GOT AN E-MAIL | GOD IS IN THE WIRED | `#8bc8d6` | `#c88a96` | `#d8c89e` | `#8fbfa8` |
| 2 | Layer:02 GIRLS | WHO IS THE USER? | WELCOME TO CYBERIA | `#9abed0` | `#c88a96` | `#d7c4a0` | `#96b8a8` |
| 3 | Layer:03 PSYCHE | I'M NOT LAIN | PSYCHE | `#9abed0` | `#c89aaa` | `#d2c498` | `#8fbfae` |
| 4 | Layer:04 RELIGION | GOD IS IN THE WIRED | RELIGION | `#8bc8d6` | `#c88a96` | `#dccca2` | `#98b89e` |
| 5 | Layer:05 DISTORTION | THIS ISN'T REAL | DISTORTION | `#8bc8d6` | `#c88a96` | `#d0c49c` | `#8cbca8` |
| 6 | Layer:06 KIDS | I'LL ALWAYS BE HERE | KIDS | `#9abed0` | `#c8a4a0` | `#d8cc9a` | `#9ebe9a` |
| 7 | Layer:07 SOCIETY | NO MATTER WHERE YOU GO, EVERYONE'S CONNECTED. | HELLO NAVI | `#8bc8d6` | `#c88a96` | `#d4c89e` | `#8ec0a4` |
| 8 | Layer:08 RUMORS | RUMORS SPREAD IN THE WIRED | DO I HAVE MAIL? | `#8bc8d6` | `#c8a89a` | `#dcd4a0` | `#a8be96` |
| 9 | Layer:09 PROTOCOL | PROTOCOL | PRESENT DAY, PRESENT TIME | `#8cc4e0` | `#be96aa` | `#d0c8a4` | `#8ebca8` |
| 10 | Layer:10 LOVE | I LOVE YOU, LAIN | LOVE | `#9abed0` | `#c88a96` | `#d8c8a6` | `#98b8a8` |
| 11 | Layer:11 INFORNOGRAPHY | THE WIRED IS EVERYWHERE | INFORNOGRAPHY | `#8ec0dc` | `#c098ac` | `#d2c8a2` | `#90bca8` |
| 12 | Layer:12 LANDSCAPE | EVERYTHING IS CONNECTED | LANDSCAPE | `#8bc8d6` | `#c8a2a4` | `#d4caa0` | `#98bea0` |
| 13 | Layer:13 EGO | I AM LAIN | EGO | `#8bc8d6` | `#c49aa4` | `#d2caa8` | `#9cb8a8` |

The four colours above are the ones that carry the identity. Each `theme.json` also defines the full set used by the shell and the applications: `crust`, `base`, `mantle`, `surface0-2`, `overlay0-2`, `text`, `subtext0-1`, `sapphire`, `peach`, `red`, `mauve`, `maroon` and `teal`.

## What each layer directory holds

```text
layer-NN/
├── theme.json          # id, num, title, quotes, lock quote, palette, Niri colours, SDDM, music
├── sddm-Main.qml       # self-contained login screen for this layer
├── wallpapers/
│   ├── layer-NN-01-1920x1080.png   # desktop wallpaper, quote printed on the art
│   ├── layer-NN-01-1600x900.png
│   ├── layer-NN-02-1920x1080.png
│   ├── layer-NN-02-1600x900.png
│   ├── art-1920x1080.png           # clean crop, used by the splash and the picker
│   └── art-1600x900.png
└── apps/               # application themes generated for this layer
```

`layers.json` at the top of `share/lain-themes/` is the index the picker and splash read: id, number, title, label, both quotes, preview path and the accent colours.

## Notes

- Layers 02–06 and 08 have no original episode stills in the source set, so the build uses stand-ins from the same collection. The look stays consistent; the art is not frame-exact.
- Rebuilding every layer after editing a palette or a quote: `lain-themes-build.py`, then `lain-theme switch layer-NN` to apply.
