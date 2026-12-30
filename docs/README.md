# Documentation

Everything a reader needs, in the order they usually need it.

| If you want to… | Read |
|-----------------|------|
| see what this looks like | [../README.md](../README.md) |
| install, upgrade or remove it | [install.md](install.md) |
| know what each of the 13 layers contains | [layers.md](layers.md) |
| change how a layer looks | [../share/lain-themes/README.md](../share/lain-themes/README.md) |
| know what came from upstream | [../share/serpantinum/UPSTREAM.md](../share/serpantinum/UPSTREAM.md) |
| reuse the art, fonts or code | [../LICENSE](../LICENSE), [../ASSETS.md](../ASSETS.md), [../CREDITS.md](../CREDITS.md) |
| work on the repository itself | [../CONTRIBUTING.md](../CONTRIBUTING.md) |

---

## How the repository is put together

Three layers, from the outside in:

```
install.sh ─────────────►  payload  ─────────────►  runtime state
(the only entry point)     share/, config/,          ~/.local/share/lain-themes
                           scripts/, distro/         ~/.config/*, ~/.local/bin
                                                     ~/.local/state/lainymedo (manifest)
```

**1. The installer.** `install.sh` is the only entry point. It copies files into `$HOME`, backs up anything it replaces under `~/.lainymedo-backup-<timestamp>/`, and records every path it added or replaced in `~/.local/state/lainymedo/`, which is what `--uninstall` reads. `install-deps.sh` is a separate, optional step that installs distribution packages and then calls the installer.

**2. The payload.** Four directories that map onto fixed destinations:

| Repository | Installed to |
|------------|--------------|
| `config/<name>/` | `~/.config/<name>/` (and `config/dmrc` → `~/.dmrc`) |
| `scripts/` | `~/.local/bin/` |
| `share/lain-themes/` | `~/.local/share/lain-themes/` |
| `share/serpantinum/` | `~/.local/share/serpantinum/` |
| `share/fonts/lain/` | `~/.local/share/fonts/lain/` |
| `share/wayland-sessions/` | `~/.local/share/wayland-sessions/` |

Because the file names under `config/` and `scripts/` *are* the paths that end up in `$HOME`, those directories are an interface, not just storage. Adding a file there installs it; renaming one breaks whatever referenced the old name. `share/` is different: only the four subdirectories above are copied, so a file placed directly in `share/` stays in the repository.

**3. The runtime.** After installation nothing in the repository is read. The desktop reads `~/.local/share/lain-themes/layer-NN/theme.json` and writes its state to `~/.local/state/serpantinum/` (`lain-layer`, `lain-splash.json`, `lain-greeting`, `lain-wallpaper-index.txt`).

## The 13 layers

Each `share/lain-themes/layer-NN/` directory is self-contained: a `theme.json` that describes the palette, Niri colours, SDDM settings and quotes; `sddm-Main.qml` for the login screen; `wallpapers/` with two desktop sizes plus clean art crops; and `apps/` with the generated application themes for that layer. [layers.md](layers.md) lists every layer with its quotes and palette values; [../share/lain-themes/README.md](../share/lain-themes/README.md) explains what a switch actually changes.

## Where the rest lives

| Path | What it is |
|------|------------|
| `assets/branding/` | Banner used at the top of the README |
| `assets/gallery/` | The 13-layer contact sheet |
| `assets/screenshots/` | Real captures from the running desktop |
| `distro/` | One package script per distribution, used by `install-deps.sh` |
| `docs/` | This index, the install guide and the layer table |
