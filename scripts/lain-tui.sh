#!/usr/bin/env bash
# lain-tui.sh — tiny Lain-styled TUI toolkit shared by install.sh / install-deps.sh.
# Source it; it never changes shell options.
#
# Environment / flags:
#   LAIN_TUI_PLAIN=1       plain ASCII output (no color, boxes, typewriter, sounds)
#   LAIN_TUI_MUTE=1        no sound cues
#   LAIN_TUI_NO_COLOR=1    keep shapes, disable ANSI color
#   LAIN_TUI_FAST=1        skip typewriter animation
#   LAIN_TUI_FORCE_COLOR=1 emit color even when stdout is not a TTY
#   LAIN_TUI_SOUND_DIR=... override the wav directory

TUI_PLAIN="${LAIN_TUI_PLAIN:-0}"
TUI_MUTE="${LAIN_TUI_MUTE:-0}"
TUI_NO_COLOR="${LAIN_TUI_NO_COLOR:-0}"
TUI_FAST="${LAIN_TUI_FAST:-0}"
TUI_FORCE_COLOR="${LAIN_TUI_FORCE_COLOR:-0}"
TUI_SOUND_DIR="${LAIN_TUI_SOUND_DIR:-}"
TUI_SOUND_OK=0
TUI_IN_TTY=0
TUI_W=66

# ------------------------------------------------------------------ colours
tui_color_init() {
  if [ -t 1 ]; then TUI_IN_TTY=1; fi
  local allow=1
  if [ "$TUI_PLAIN" = 1 ] || [ "$TUI_NO_COLOR" = 1 ] || [ -n "${NO_COLOR:-}" ]; then
    allow=0
  fi
  if [ "$TUI_FORCE_COLOR" != 1 ] && [ "$TUI_IN_TTY" != 1 ]; then
    allow=0
  fi
  if [ "${TERM:-dumb}" = "dumb" ]; then allow=0; fi

  TUI_RESET=""; TUI_BOLD=""; TUI_DIM=""; TUI_ITALIC=""
  C_CRUST=""; C_BASE=""; C_MANTLE=""; C_SURF0=""; C_SURF1=""; C_SURF2=""
  C_TEXT=""; C_SUB=""; C_BLUE=""; C_CREAM=""; C_PINK=""; C_GREEN=""
  C_RED=""; C_YELLOW=""; C_MAUVE=""; C_BG=""

  [ "$allow" = 1 ] || return 0

  if [ "${COLORTERM:-}" = "truecolor" ] || [ "${COLORTERM:-}" = "24bit" ] || [ "$TUI_FORCE_COLOR" = 1 ]; then
    TUI_RESET=$'\033[0m'; TUI_BOLD=$'\033[1m'; TUI_DIM=$'\033[2m'; TUI_ITALIC=$'\033[3m'
    C_CRUST=$'\033[38;2;6;9;9m'
    C_BASE=$'\033[38;2;14;20;20m'
    C_MANTLE=$'\033[38;2;10;16;16m'
    C_SURF0=$'\033[38;2;24;36;36m'
    C_SURF1=$'\033[38;2;36;52;52m'
    C_SURF2=$'\033[38;2;50;70;70m'
    C_TEXT=$'\033[38;2;228;240;240m'
    C_SUB=$'\033[38;2;172;200;198m'
    C_BLUE=$'\033[38;2;139;200;214m'
    C_CREAM=$'\033[38;2;212;202;160m'
    C_YELLOW=$'\033[38;2;212;202;160m'
    C_PINK=$'\033[38;2;200;162;164m'
    C_GREEN=$'\033[38;2;152;190;160m'
    C_RED=$'\033[38;2;176;120;112m'
    C_MAUVE=$'\033[38;2;164;190;190m'
    C_BG=$'\033[48;2;14;20;20m'
  else
    TUI_RESET=$'\033[0m'; TUI_BOLD=$'\033[1m'; TUI_DIM=$'\033[2m'; TUI_ITALIC=$'\033[3m'
    C_CRUST=$'\033[38;5;232m'
    C_BASE=$'\033[38;5;233m'
    C_MANTLE=$'\033[38;5;233m'
    C_SURF0=$'\033[38;5;235m'
    C_SURF1=$'\033[38;5;236m'
    C_SURF2=$'\033[38;5;238m'
    C_TEXT=$'\033[38;5;255m'
    C_SUB=$'\033[38;5;152m'
    C_BLUE=$'\033[38;5;116m'
    C_CREAM=$'\033[38;5;186m'
    C_YELLOW=$'\033[38;5;186m'
    C_PINK=$'\033[38;5;181m'
    C_GREEN=$'\033[38;5;108m'
    C_RED=$'\033[38;5;131m'
    C_MAUVE=$'\033[38;5;109m'
    C_BG=$'\033[48;5;233m'
  fi
}

# ------------------------------------------------------------------ sounds
tui_sound_init() {
  TUI_SOUND_OK=0
  [ "$TUI_PLAIN" = 1 ] && return 0
  [ "$TUI_MUTE" = 1 ] && return 0
  [ "$TUI_IN_TTY" = 1 ] || [ "${LAIN_TUI_SOUND_FORCE:-0}" = 1 ] || return 0
  local d
  for d in "$TUI_SOUND_DIR" \
           "${HOME:-/tmp}/.local/share/serpantinum/src/assets/sounds/lain" \
           "${LAIN_REPO:-}/share/serpantinum/src/assets/sounds/lain"; do
    [ -n "$d" ] && [ -f "$d/click.wav" ] && { TUI_SOUND_DIR="$d"; TUI_SOUND_OK=1; return 0; }
  done
  return 0
}

tui_sound() {
  [ "$TUI_SOUND_OK" = 1 ] || return 0
  local name="$1" vol="${2:-0.35}" file="$TUI_SOUND_DIR/${1}.wav"
  [ -f "$file" ] || return 0
  if command -v pw-play >/dev/null 2>&1; then
    ( pw-play --volume="$vol" "$file" >/dev/null 2>&1 & ) >/dev/null 2>&1
  elif command -v paplay >/dev/null 2>&1; then
    ( paplay --volume="$vol" "$file" >/dev/null 2>&1 & ) >/dev/null 2>&1
  elif command -v ffplay >/dev/null 2>&1; then
    ( ffplay -nodisp -autoexit -loglevel quiet -volume 60 "$file" >/dev/null 2>&1 & ) >/dev/null 2>&1
  fi
}

# ------------------------------------------------------------------ glyphs
tui_glyphs() {
  if [ "$TUI_PLAIN" = 1 ] || [ "${TERM:-dumb}" = "dumb" ]; then
    G_TL="+"; G_TR="+"; G_BL="+"; G_BR="+"; G_H="="; G_V="|"; G_TEE="+"; G_BTEE="+"
    G_LTEE="+"; G_RTEE="+"; G_DTL="+"; G_DTR="+"; G_DBL="+"; G_DBR="+"; G_DH="="; G_DV="|"
    G_OK="[OK]"; G_WARN="[!!]"; G_ERR="[XX]"; G_ARROW="->"; G_DOT="-"; G_BAR="#"
  else
    G_TL="┌"; G_TR="┐"; G_BL="└"; G_BR="┘"; G_H="─"; G_V="│"; G_TEE="┬"; G_BTEE="┴"
    G_LTEE="├"; G_RTEE="┤"; G_DTL="╔"; G_DTR="╗"; G_DBL="╚"; G_DBR="╝"; G_DH="═"; G_DV="║"
    G_OK="✔"; G_WARN="▲"; G_ERR="✖"; G_ARROW="→"; G_DOT="·"; G_BAR="█"
  fi
}

# strip ANSI width
tui_strip() { printf '%s' "$1" | sed -E $'s/\033\\[[0-9;]*[A-Za-z]//g'; }

tui_repeat() {
  local ch="$1" n="$2" out=""
  while [ "$n" -gt 0 ] 2>/dev/null; do out="$out$ch"; n=$((n - 1)); done
  printf '%s' "$out"
}

tui_type() {
  local text="$1" i ch
  if [ "$TUI_PLAIN" = 1 ] || [ "$TUI_FAST" = 1 ] || [ "$TUI_IN_TTY" != 1 ]; then
    printf '%s\n' "$text"; return 0
  fi
  local len=${#text}
  for ((i = 0; i < len; i++)); do
    ch="${text:i:1}"
    printf '%s' "$ch"
    case "$ch" in
      "."|"!"|"?") sleep 0.02 ;;
      *) sleep 0.003 ;;
    esac
  done
  printf '\n'
}

# ------------------------------------------------------------------ banner
tui_banner() {
  local subtitle="${1:-present day, present time.}"
  tui_glyphs
  if [ "$TUI_PLAIN" = 1 ]; then
    printf 'LAINYMEDO // NIRI 26.04 + SERPANTINUM // 13 LAYERS // NAVI OS\n'
    [ -n "$subtitle" ] && printf '  %s\n' "$subtitle"
    return 0
  fi
  local art=(
    '██╗      █████╗ ██╗███╗   ██╗'
    '██║     ██╔══██╗██║████╗  ██║'
    '██║     ███████║██║██╔██╗ ██║'
    '██║     ██╔══██║██║██║╚██╗██║'
    '███████╗██║  ██║██║██║ ╚████║'
    '╚══════╝╚═╝  ╚═╝╚═╝╚═╝  ╚═══╝'
  )
  local inner=$((TUI_W - 2)) row pad sp
  printf '%s%s%s%s%s\n' "${C_BLUE}${TUI_BOLD}" "$G_DTL" "$(tui_repeat "$G_DH" "$inner")" "$G_DTR" "$TUI_RESET"
  for row in "${art[@]}"; do
    pad=$(( (inner - ${#row}) / 2 ))
    [ "$pad" -lt 0 ] && pad=0
    sp="$(tui_repeat ' ' "$pad")"
    printf '%s%s%s%s%s%s%s%s%s%s\n' "${C_BLUE}${TUI_BOLD}" "$G_DV" "$TUI_RESET" \
      "$sp" "${C_BLUE}${TUI_BOLD}" "$row" "$TUI_RESET" \
      "$(tui_repeat ' ' $((inner - pad - ${#row})))" "${C_BLUE}${G_DV}" "${TUI_RESET}"
  done
  # subtitle row
  local sub="  ${subtitle}"
  local subw=$(( ${#sub} ))
  printf '%s%s%s%s%s%s%s%s%s%s\n' "${C_BLUE}${TUI_BOLD}" "$G_DV" "$TUI_RESET" \
    "${C_CREAM}${TUI_ITALIC}" "$sub" "${TUI_RESET}" \
    "$(tui_repeat ' ' $((inner - subw)))" "${C_BLUE}${G_DV}" "${TUI_RESET}"
  printf '%s%s%s%s%s\n' "${C_BLUE}${TUI_BOLD}" "$G_BL$(tui_repeat "$G_DH" "$inner")${G_BR}" "${TUI_RESET}"
}

# double-boxed section title, e.g. tui_stage "1/5" "SHARE" "themes • shell • fonts"
tui_stage() {
  local num="$1" name="$2" note="${3:-}"
  tui_glyphs
  local label=" ${num} ${name} "
  [ -n "$note" ] && label=" ${num} ${name} :: ${note} "
  if [ "$TUI_PLAIN" = 1 ]; then
    printf '\n== %s ==\n' "$label"
    return 0
  fi
  local fill=$((TUI_W - 4 - ${#label}))
  [ "$fill" -lt 0 ] && fill=0
  printf '\n%s%s%s%s%s%s %s%s%s%s\n' "${C_PINK}${TUI_BOLD}" "$G_DTL" "$G_DH" "$G_DH" "$TUI_RESET" \
    "${C_PINK}${TUI_BOLD}${label}${C_BLUE}${TUI_RESET}" \
    "$(tui_repeat "$G_DH" "$fill")" "${C_BLUE}" "${G_DTR}" "${TUI_RESET}"
}

tui_stage_end() {
  tui_glyphs
  if [ "$TUI_PLAIN" = 0 ]; then
    printf '%s%s%s%s\n' "${C_BLUE}" "$G_BL$(tui_repeat "$G_DH" $((TUI_W - 2)))${G_BR}" "${TUI_RESET}"
  fi
}

# item line with colored tag
tui_item() {
  local tag="$1" msg="$2" col="${3:-$C_SUB}"
  if [ "$TUI_PLAIN" = 1 ]; then
    printf '  %-8s %s\n' "$tag" "$msg"
  else
    printf '  %s%s%-8s%s %s%s%s\n' "${TUI_RESET}" "${C_MAUVE}${TUI_BOLD}" "$tag" "${TUI_RESET}" "$col" "$msg" "${TUI_RESET}"
  fi
}

tui_info() { tui_item "$G_ARROW" "$1" "${C_SUB}"; }
tui_ok()   { tui_item "$G_OK" "$1" "${C_GREEN}"; }
tui_warn() { tui_item "$G_WARN" "$1" "${C_YELLOW}"; tui_sound denied 0.25; }
tui_err()  { tui_item "$G_ERR" "$1" "${C_RED}"; tui_sound denied 0.3; }
tui_note() {
  if [ "$TUI_PLAIN" = 1 ]; then printf '  - %s\n' "$1"
  else printf '  %s%s%s%s\n' "${C_SURF2}" "$G_DOT" "${TUI_RESET}" "${C_SUB} $1${TUI_RESET}"; fi
}

# ------------------------------------------------------------------ boxes
tui_rule() {
  tui_glyphs
  if [ "$TUI_PLAIN" = 1 ]; then printf -- '-- %s %s\n' "$1" "$(tui_repeat '-' $((TUI_W - 6 - ${#1})))"
  else printf '%s%s %s %s%s%s\n' "${C_SURF2}" "$G_LTEE" "$1" "$(tui_repeat "$G_H" $((TUI_W - 5 - ${#1})))${G_RTEE}" "${TUI_RESET}"; fi
}

tui_box_open() {
  local title="${1:-}"
  tui_glyphs
  if [ "$TUI_PLAIN" = 1 ]; then
    [ -n "$title" ] && printf '\n-- %s --\n' "$title"
    return 0
  fi
  local inner=$((TUI_W - 2))
  if [ -n "$title" ]; then
    local t=" ${title} "
    local fill=$((inner - 2 - ${#t}))
    [ "$fill" -lt 0 ] && fill=0
    printf '\n%s%s%s%s%s%s%s\n' "${C_BLUE}${TUI_BOLD}" "$G_DTL" "$G_DH" "${C_CREAM}${TUI_BOLD}" "$t" \
      "${C_BLUE}$(tui_repeat "$G_DH" "$fill")${G_DTR}" "${TUI_RESET}"
  else
    printf '\n%s%s%s%s%s\n' "${C_BLUE}" "$G_DTL" "$(tui_repeat "$G_DH" "$inner")" "$G_DTR" "${TUI_RESET}"
  fi
}

tui_box_line() {
  local text="$1" color="${2:-$C_TEXT}"
  if [ "$TUI_PLAIN" = 1 ]; then printf '  %s\n' "$text"; return 0; fi
  local raw inner
  raw="$(tui_strip "$text")"
  inner=$((TUI_W - 4))
  local pad=$((inner - ${#raw}))
  [ "$pad" -lt 0 ] && pad=0
  printf '%s%s%s %s%s%s%s%s%s%s\n' "${C_BLUE}" "$G_DV" "${TUI_RESET}" "$color" "$text" "${TUI_RESET}" \
    "$(tui_repeat ' ' "$pad")" "${C_BLUE}" "${G_DV}" "${TUI_RESET}"
}

tui_box_wrap() {
  local text="$1" color="${2:-$C_TEXT}" max=$((TUI_W - 4))
  if [ "$TUI_PLAIN" = 1 ]; then printf '  %s\n' "$text"; return 0; fi
  local line="" word
  for word in $text; do
    if [ -z "$line" ]; then line="$word"
    elif [ $(( ${#line} + 1 + ${#word} )) -le "$max" ]; then line="$line $word"
    else tui_box_line "$line" "$color"; line="$word"; fi
  done
  [ -n "$line" ] && tui_box_line "$line" "$color"
  return 0
}

tui_box_close() {
  tui_glyphs
  if [ "$TUI_PLAIN" = 1 ]; then printf -- '--\n'; return 0; fi
  printf '%s%s%s%s%s\n' "${C_BLUE}" "$G_DBL" "$(tui_repeat "$G_DH" $((TUI_W - 2)))" "$G_DBR" "${TUI_RESET}"
}

# ------------------------------------------------------------------ spinner
TUI_LAST_LOG=""
tui_spin_run() {
  local label="$1"; shift
  local log rc pid frames=('|' '/' '-' '\') f=0
  log="$(mktemp "${TMPDIR:-/tmp}/lain-tui.XXXXXX")"
  TUI_LAST_LOG="$log"
  if [ "$TUI_PLAIN" = 1 ] || [ "$TUI_IN_TTY" != 1 ] || [ "$TUI_FAST" = 1 ]; then
    if "$@" >"$log" 2>&1; then
      tui_ok "$label"; rm -f "$log"; TUI_LAST_LOG=""; return 0
    else
      rc=$?
      tui_err "$label (exit $rc)"
      [ -s "$log" ] && tail -n 12 "$log" | sed 's/^/      /' >&2
      rm -f "$log"; TUI_LAST_LOG=""; return "$rc"
    fi
  fi
  "$@" >"$log" 2>&1 &
  pid=$!
  printf '  %s%s%s %s' "${C_BLUE}" "${frames[0]}" "${TUI_RESET}" "$label"
  while kill -0 "$pid" 2>/dev/null; do
    f=$(( (f + 1) % 4 ))
    printf '\r  %s%s%s %s%s%s' "${C_BLUE}${TUI_BOLD}" "${frames[$f]}" "${TUI_RESET}" "${C_TEXT}" "$label" "${TUI_RESET}"
    sleep 0.08
  done
  wait "$pid"; rc=$?
  printf '\r\033[K'
  if [ "$rc" -eq 0 ]; then
    tui_ok "$label"; tui_sound click 0.22; rm -f "$log"; TUI_LAST_LOG=""
  else
    tui_err "$label (exit $rc)"
    [ -s "$log" ] && tail -n 14 "$log" | sed 's/^/      /' >&2
    rm -f "$log"; TUI_LAST_LOG=""
  fi
  return "$rc"
}

# ------------------------------------------------------------------ kitty
# Relaunch inside kitty with the Lain fonts/colors if requested or offered.
# Usage: tui_maybe_kitty <script> [args...]
tui_maybe_kitty() {
  local script="$1"; shift
  [ "${LAIN_TUI_IN_KITTY:-0}" = 1 ] && return 0
  [ "$TUI_PLAIN" = 1 ] && return 0
  [ -n "${LAIN_NO_KITTY:-}" ] && return 0
  command -v kitty >/dev/null 2>&1 || return 0
  # Only when attached to a terminal, and never re-enter recursively.
  local want="${LAIN_TUI_KITTY:-0}"
  if [ "$want" != 1 ] && [ "${LAIN_TUI_KITTY_PROMPT_DONE:-0}" != 1 ] && [ -t 0 ] && [ -t 1 ]; then
    LAIN_TUI_KITTY_PROMPT_DONE=1
    printf '  %sRelaunch inside kitty with the Lain pixel fonts? [y/N]%s ' "${C_CREAM}" "${TUI_RESET}"
    local ans=""
    read -r ans || ans=""
    case "$ans" in y|Y|yes|YES) want=1 ;; esac
  fi
  [ "$want" = 1 ] || return 0
  local font_args=(-o font_family='Departure Mono' -o bold_font='Pixelify Sans' -o italic_font='Departure Mono' -o font_size=12.0)
  local bg_args=(-o background='#060909' -o foreground='#e4f0f0'
                -o selection_background='#8bc8d6' -o selection_foreground='#060909'
                -o cursor='#c8a2a4' -o url_color='#d4caa0')
  local old="${LAIN_TUI_IN_KITTY:-0}"
  export LAIN_TUI_IN_KITTY=1
  # kitty writes the OSC 11 background so even fallback shells match.
  exec kitty --class lain-installer --title 'LAINYMEDO // NAVI OS' \
    "${font_args[@]}" "${bg_args[@]}" --hold \
    env LAIN_TUI_IN_KITTY=1 LAIN_TUI_KITTY=0 \
    bash "$script" "$@"
}

tui_kitty_osc() {
  [ "${LAIN_TUI_IN_KITTY:-0}" = 1 ] || return 0
  [ "$TUI_PLAIN" = 1 ] && return 0
  # OSC 11: set terminal background colour (ignored by terminals that don't support it)
  printf '\033]11;#0b1010\033\\'
}
