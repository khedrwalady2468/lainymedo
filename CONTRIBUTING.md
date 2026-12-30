# Contributing

This is a personal fan project. Bug reports, fixes and layer art are welcome; the rules below are what keeps the installer working.

## Layout rules

Two directories are an interface, not storage:

- **`config/<name>/`** is copied to `~/.config/<name>/` (and `config/dmrc` to `~/.dmrc`).
- **`scripts/`** is copied to `~/.local/bin/`, and every file in it is made executable.

So: adding a file there installs it, and renaming one breaks whatever referenced the old name. Do not add notes or READMEs to those directories — they would land in `$HOME`. Documentation goes in `docs/`.

`share/` is different: only `lain-themes/`, `serpantinum/`, `fonts/lain/` and `wayland-sessions/` are copied, so a file placed directly in `share/` stays in the repository.

Anything that changes a path used by `install.sh` or by a script has to change both sides in the same commit. `./install.sh --dry-run` is the fastest way to see what a change actually installs.

## Test an install before opening a pull request

Always install into a throwaway `$HOME`, never into your own:

```bash
tmp="$(mktemp -d)"
HOME="$tmp" ./install.sh --yes --plain --no-services
HOME="$tmp" PATH="$tmp/.local/bin:$PATH" ./install.sh --uninstall   # and check it unwinds
```

Add `--force` if the machine lacks the required tools (`python3`, `jq`, `ffmpeg`); the installer refuses to run without them otherwise.

Then switch every layer, because a broken palette or a missing wallpaper only shows up on the layer that uses it:

```bash
tmp="$(mktemp -d)"
HOME="$tmp" ./install.sh --yes --plain --no-services
for i in $(seq -w 1 13); do
  HOME="$tmp" PATH="$tmp/.local/bin:$PATH" LAIN_THEME_QUIET=1 lain-theme switch "layer-$i" || echo "FAILED layer-$i"
done
```

`LAIN_THEME_QUIET=1` skips sounds, notifications and the shell reload, so the loop runs without a graphical session. That is also why it cannot catch QML errors — if you touched a `.qml` file, check it in a real session with `quickshell -p <file>` or `lain-theme switch layer-NN` without the quiet flag, and look at `quickshell.log`.

## Checks to run by hand

There is no CI yet. Before a pull request:

```bash
bash -n install.sh install-deps.sh scripts/*        # syntax
python3 -m py_compile scripts/*.py                   # syntax
jq empty share/lain-themes/layers.json share/lain-themes/layer-*/theme.json \
         config/serpantinum/settings.json            # every JSON file parses
./install.sh --dry-run                               # the tree still installs
```

If you have `shellcheck` and `qmllint` installed, run them on the files you touched. `qmllint` is the only thing that catches a QML file referencing an asset that is not there.

## Theme changes

Layer suites are generated. Edit the source and the scripts under `scripts/`, then rebuild rather than hand-editing `share/lain-themes/layer-*/`:

```bash
scripts/lain-themes-build.py            # all 13 layers, wallpapers, SDDM templates, layers.json
scripts/lain-theme-apps.py layer-01     # only the application themes for one layer
scripts/lain-theme switch layer-01      # apply and look at it
```

A hand edit inside a `layer-NN/` directory survives until the next build, and then it is gone.

## What not to commit

- Music files (copyrighted), the Piper model, and anything under `~/.local/share/lain-voice/`.
- Build inputs: `share/lain-themes/ref/`, `share/lain-themes/anime-stills/` — they are gitignored; commit the wallpapers they produce.
- Backups, `__pycache__`, editor droppings.

## Licence

Keep the split that is already there:

- Original code, configs, scripts and theme definitions are **MIT**.
- Everything under `share/serpantinum/` is **AGPL-3.0-or-later**, because it is a modified copy of an AGPL project. If you change anything in there, update `share/serpantinum/UPSTREAM.md` with what you changed — that file is the AGPL §5 modification notice.
- Art and fonts are **not** MIT. Before adding an image or a font, check `ASSETS.md` and `CREDITS.md` for how the existing ones are attributed, and add the same kind of entry.

## Commits and pull requests

- One subject line in English, imperative, no trailing period: `theme: fix layer-07 quote overflow`.
- Say what you ran in the pull request body, especially the throwaway-`$HOME` install and the layer loop.
- Screenshots help for anything visual. If you could not verify a change in a real session, say so instead of implying it was tested.
