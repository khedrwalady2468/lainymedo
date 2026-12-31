#!/usr/bin/env python3
"""lain_story.py — shared ink, state and daily readers for the Annex 7 stories.

Every story here is local text. No network, no daemons, no reading of the
reader's files, no streaks, no sound unless --voice is asked for and the
silence switch is off. State lives under ~/.local/state/lainymedo/story/.
"""
from __future__ import annotations

import datetime as dt
import json
import os
import shutil
import subprocess
import sys
import tempfile
import textwrap

HOME = os.path.expanduser("~")
ROOT = os.path.join(HOME, ".local/share/lain-themes")
STORY_DIR = os.path.join(ROOT, "story")
IDEAS_DIR = os.path.join(STORY_DIR, "ideas")
STATE_DIR = os.path.join(HOME, ".local/state/lainymedo/story")
QUIET_FLAG = os.path.join(HOME, ".local/state/lainymedo/quiet")
VOICE_BIN = os.path.join(HOME, ".local/bin/lain-voice")

DEFAULT_PALETTE = {
    "blue": "#8cc4e0", "pink": "#be96aa", "yellow": "#d0c8a4",
    "green": "#8ebca8", "text": "#e2ecf4", "subtext0": "#a8c0d8",
    "overlay0": "#587090", "base": "#0c131a", "crust": "#05080b",
}

USE_COLOR = sys.stdout.isatty() and not os.environ.get("NO_COLOR")


def rgb(hex_color: str):
    h = (hex_color or "").lstrip("#")
    if len(h) != 6:
        h = "8cc4e0"
    try:
        return tuple(int(h[i:i + 2], 16) for i in (0, 2, 4))
    except ValueError:
        return (140, 196, 224)


def paint(text: str, color: str, bold: bool = False, dim: bool = False) -> str:
    if not USE_COLOR:
        return text
    r, g, b = rgb(color)
    codes = []
    if bold:
        codes.append("1")
    if dim:
        codes.append("2")
    codes.append(f"38;2;{r};{g};{b}")
    return f"\x1b[{';'.join(codes)}m{text}\x1b[0m"


def load_palette() -> dict:
    pal = dict(DEFAULT_PALETTE)
    try:
        with open(os.path.join(HOME, ".local/state/serpantinum/lain-layer")) as f:
            tid = f.read().strip()
        if tid.startswith("layer-") and len(tid) == 8 and tid[6:].isdigit():
            with open(os.path.join(ROOT, tid, "theme.json")) as f:
                t = json.load(f)
            for k in pal:
                if isinstance(t.get("palette", {}).get(k), str):
                    pal[k] = t["palette"][k]
    except Exception:
        pass
    return pal


PAL = load_palette()


def cols() -> int:
    try:
        return max(62, min(96, shutil.get_terminal_size((88, 24)).columns))
    except Exception:
        return 88


def quiet_active() -> bool:
    return os.path.exists(QUIET_FLAG)


def load_data(name: str) -> dict:
    path = os.path.join(IDEAS_DIR, f"{name}.json")
    with open(path, encoding="utf-8") as f:
        data = json.load(f)
    if isinstance(data, list):
        data = {"title": name, "entries": data}
    entries = data.get("entries", [])
    for i, e in enumerate(entries, 1):
        e["_id"] = i
    data["entries"] = entries
    return data


def state_path(key: str) -> str:
    return os.path.join(STATE_DIR, f"{key}.json")


def load_state(key: str, extra: dict | None = None):
    today = dt.date.today()
    started = today
    read = set()
    try:
        with open(state_path(key), encoding="utf-8") as f:
            raw = json.load(f)
        started = dt.date.fromisoformat(str(raw.get("started", "")))
        read = {int(x) for x in raw.get("read", []) if str(x).isdigit()}
        extra = {k: raw[k] for k in (extra or {}) if k in raw}
    except Exception:
        pass
    return started, read, (extra or {})


def save_state(key: str, started, read, extra: dict | None = None):
    os.makedirs(STATE_DIR, exist_ok=True)
    data = {"started": started.isoformat(), "read": sorted(read)}
    for k, v in (extra or {}).items():
        data[k] = v
    fd, tmp = tempfile.mkstemp(prefix=f".{key}-", dir=STATE_DIR)
    try:
        with os.fdopen(fd, "w", encoding="utf-8") as f:
            json.dump(data, f, indent=2, ensure_ascii=False)
            f.write("\n")
        os.replace(tmp, state_path(key))
    finally:
        if os.path.exists(tmp):
            os.unlink(tmp)


def unlocked_count(started, total: int) -> int:
    return min(total, max(0, (dt.date.today() - started).days) + 1)


def wrap_block(text: str, width: int, indent: str = "  ") -> list[str]:
    out = []
    for raw in str(text).splitlines():
        if not raw.strip():
            out.append("")
            continue
        if raw.startswith((" ", "\t")):
            avail = max(12, width - len(indent))
            out.extend(indent + raw[i:i + avail] for i in range(0, max(1, len(raw)), avail))
            continue
        for line in textwrap.wrap(raw, width=max(20, width - len(indent)),
                                  break_long_words=False, break_on_hyphens=False) or [""]:
            out.append(indent + line)
    return out


def box_header(left: str, right: str = "", color: str | None = None):
    width = cols()
    color = color or PAL["overlay0"]
    inner = width - 4
    right = right[:max(0, inner - len(left) - 2)]
    gap = max(1, inner - len(left) - len(right))
    print(paint("╔" + "═" * (width - 2) + "╗", color))
    print(paint("║ ", color) + paint(left[:inner], PAL["blue"], bold=True) +
          " " * gap + paint(right, PAL["yellow"]) + paint(" ║", color))
    print(paint("╚" + "═" * (width - 2) + "╝", color))


def rule():
    print(paint("  " + "─" * max(10, cols() - 4), PAL["overlay0"], dim=True))


def speak(text: str, volume: str = "0.8"):
    if quiet_active():
        print(paint("  (voice is off: lain-off is active)", PAL["overlay0"], dim=True))
        return
    voice = VOICE_BIN if os.path.exists(VOICE_BIN) else shutil.which("lain-voice")
    if not voice:
        print(paint("  (lain-voice not found; stays text-only)", PAL["overlay0"], dim=True))
        return
    try:
        sys.stdout.flush()
        subprocess.run([voice, "say", text.replace("\x1b", "")], check=False, timeout=240)
    except Exception:
        print(paint("  (the voice could not finish; the page is still here)", PAL["overlay0"], dim=True))


KIND_COLORS = (("ERR", "yellow"), ("OBIT", "yellow"), ("DEAD", "yellow"),
               ("LOST", "green"), ("FOUND", "green"), ("COMMENT", "blue"),
               ("NOTICE", "pink"), ("NIGHT", "pink"), ("ENTRY", "blue"))


def kind_color(kind: str) -> str:
    k = kind.upper()
    for prefix, name in KIND_COLORS:
        if k.startswith(prefix):
            return PAL[name]
    return PAL["blue"]


def render_entry(entry: dict, idx: int, total: int, header_left: str, header_right: str,
                 footer: str = ""):
    width = cols()
    kind = str(entry.get("kind", "ENTRY")).upper()
    box_header(header_left, header_right)
    print()
    print(paint(f"  {kind}", kind_color(kind), bold=True) + paint("  //  ", PAL["overlay0"]) +
          paint(str(entry.get("title", "")), PAL["text"], bold=True))
    if entry.get("filed"):
        print(paint(f"  filed: {entry['filed']}", PAL["overlay0"], dim=True))
    rule()
    for key, color in (("from", PAL["text"]), ("to", PAL["subtext0"]), ("subj", PAL["blue"])):
        val = entry.get(key)
        if not val:
            continue
        prefix = f"  {key:<5}: "
        wrapped = wrap_block(str(val), width - 10, indent="")
        for j, line in enumerate(wrapped):
            print((paint(prefix, PAL["overlay0"]) if j == 0 else " " * len(prefix)) + paint(line, color))
    if any(entry.get(k) for k in ("from", "to", "subj")):
        rule()
    for line in wrap_block(str(entry.get("body", "")), width - 4):
        if line == "":
            print()
        elif line.startswith("  ") and (line[:3] == "   " or "  " in line[2:]):
            print(paint("  " + line.strip(), PAL["subtext0"]))
        else:
            print(paint(line, PAL["text"]))
    if entry.get("navi"):
        print()
        note_w = max(42, min(width - 8, 86))
        print("  " + paint("┌─ NAVI // margin " + "─" * max(1, note_w - 19), PAL["pink"], dim=True))
        for line in wrap_block(str(entry["navi"]), note_w - 4, indent=""):
            print("  " + paint("│ ", PAL["pink"], dim=True) + paint(line, PAL["pink"]))
        print("  " + paint("└" + "─" * max(1, note_w - 2), PAL["pink"], dim=True))
    print()
    print(paint(f"  — {footer or 'filed.'} [{idx} of {total}]", PAL["overlay0"], dim=True))


def default_footer(key: str, data: dict) -> str:
    cmds = data.get("commands") or f"{data.get('command', 'lain-' + key)} list  ·  {data.get('command', 'lain-' + key)} N  ·  --voice"
    return f"  {cmds}"


def run_linear(key: str, argv: list[str], cmd_name: str | None = None) -> int:
    """Daily reader: one entry arrives per night from first open."""
    try:
        data = load_data(key)
    except Exception as e:
        print(f"{cmd_name or key}: cannot open story data: {e}", file=sys.stderr)
        return 1
    entries = data["entries"]
    if not entries:
        print(f"{cmd_name or key}: the folder is empty", file=sys.stderr)
        return 1
    cmd_name = cmd_name or data.get("command", f"lain-{key}")
    header_left = data.get("header", data.get("title", cmd_name.upper()))
    title = data.get("title", header_left)
    args = list(argv)
    voice = False
    for flag in ("--voice", "--read-aloud", "--read"):
        if flag in args:
            voice = True
            args.remove(flag)
    if args and args[0] in ("-h", "--help", "help"):
        print(f"{cmd_name} [next|N|list|status|--voice]\n\n{data.get('subtitle', title)}\n"
              f"One entry arrives per night from first open. No streaks, no sound by default.")
        return 0
    started, read, _ = load_state(key)
    existed = os.path.exists(state_path(key))
    total = len(entries)
    unlocked = unlocked_count(started, total)
    if not existed:
        save_state(key, started, read)

    cmd = args[0] if args else "next"
    if cmd in ("list", "ls", "trays"):
        print()
        print(paint(f"  {title} // INDEX", PAL["blue"], bold=True))
        print(paint(f"  arrived: {unlocked}/{total}   read: {len(read & set(range(1, total + 1)))}   "
                    f"the folder keeps no streak.", PAL["overlay0"], dim=True))
        print()
        for e in entries:
            i = e["_id"]
            kind = str(e.get("kind", "ENTRY")).upper()
            if i > unlocked:
                print(paint(f"  {i:02d}  sealed   {'—':<14}  —", PAL["overlay0"], dim=True))
            else:
                status = "read  " if i in read else "unread"
                color = PAL["overlay0"] if i in read else PAL["green"]
                print(paint(f"  {i:02d}  ", PAL["overlay0"]) + paint(status, color) +
                      paint(f" {kind:<14}  {e.get('title', '')}", PAL["text"] if i not in read else PAL["subtext0"]))
        print()
        return 0
    if cmd in ("status", "info"):
        nights = (dt.date.today() - started).days
        read_count = len(read & set(range(1, total + 1)))
        print()
        print(paint(f"  {title} // STATUS", PAL["blue"], bold=True))
        print(f"  opened first: {started.isoformat()}   nights elapsed: {nights}")
        due = ""
        if unlocked < total:
            due = f"   next due: {(started + dt.timedelta(days=nights + 1)).isoformat()}"
        print(f"  arrived: {unlocked}/{total}   read: {read_count}/{total}{due}")
        print("  nothing is lost if you miss a night; the entries wait.")
        print()
        return 0
    if cmd in ("next", "open", "read"):
        unread = [e for e in entries if e["_id"] <= unlocked and e["_id"] not in read]
        if not unread:
            print()
            if unlocked < total:
                due = (started + dt.timedelta(days=(dt.date.today() - started).days + 1)).isoformat()
                print(paint(f"  The tray is empty tonight. The next entry is due on {due}.", PAL["yellow"]))
                print(paint("  Nothing is lost if you miss a night.", PAL["overlay0"], dim=True))
            else:
                print(paint("  The tray is empty. You have read the whole record.", PAL["yellow"]))
                print(paint(f"  Earlier entries are still here: {cmd_name} 1 … {cmd_name} {total}", PAL["overlay0"], dim=True))
            print()
            return 0
        entry = unread[0]
    else:
        token = cmd[1:] if cmd.startswith("#") else cmd
        if not token.isdigit():
            print(f"usage: {cmd_name} [next|N|list|status|--voice]", file=sys.stderr)
            return 2
        wanted = int(token)
        entry = next((e for e in entries if e["_id"] == wanted), None)
        if entry is None:
            print(f"{cmd_name}: no entry numbered {wanted}", file=sys.stderr)
            return 1
        if wanted > unlocked:
            due = (started + dt.timedelta(days=wanted - 1)).isoformat()
            print(paint(f"  Entry {wanted:02d} is sealed until {due.isoformat()}.", PAL["yellow"]))
            print(paint("  The folder does not open pages early. It will wait.", PAL["overlay0"], dim=True))
            return 1

    render_entry(entry, entry["_id"], total, header_left, f"[ {entry['_id']:02d} / {total:02d} ]",
                 footer=default_footer(key, data).strip())
    print(paint(f"  {default_footer(key, data)}", PAL["overlay0"], dim=True))
    print()
    if entry["_id"] not in read:
        read.add(entry["_id"])
        save_state(key, started, read)
    if voice:
        speak(f"{title}. {entry.get('title', '')}. {entry.get('body', '')}")
    return 0
