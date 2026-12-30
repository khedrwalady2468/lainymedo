# Serial Experiments Lain LAYER terminal effects (auto-loaded fish).
set -g LAIN_THEME_DIR ~/.local/share/lain-themes

function lain-layer-id -d "Current active Lain layer id"
    cat ~/.local/state/serpantinum/lain-layer 2>/dev/null; or echo layer-07
end

function lain-layer-json -d "Current layer theme.json path"
    set -l id (lain-layer-id)
    echo "$LAIN_THEME_DIR/$id/theme.json"
end

function lainfetch -d "Fastfetch with the active Lain layer theme"
    fastfetch --config ~/.config/fastfetch/config.jsonc $argv
end

function lainlayers -d "Open the stacked Lain LAYER selector"
    ~/.local/bin/lain-layers
end

function lainlayer -d "Switch Lain layer: list | status | switch layer-NN | next | prev | random"
    ~/.local/bin/lain-theme $argv
end

function lainquotes -d "Print a quote from the active Lain layer"
    set -l j (lain-layer-json)
    if test -f "$j"
        set -l qs (jq -r '.quotes[]' "$j")
        set -l q $qs[(random 1 (count $qs))]
        set -l c (jq -r '.palette.blue' "$j")
        set_color "$c"; echo "  // $q"; set_color normal
    end
end

function lainboot -d "Animated NAVI OS / Lain layer boot sequence"
    set -l j (lain-layer-json)
    set -l label (jq -r '.label' "$j")
    set -l quote (jq -r '.quotes[0]' "$j")
    set -l c (jq -r '.palette.blue' "$j")
    set -l p (jq -r '.palette.pink' "$j")
    set -l g (jq -r '.palette.green' "$j")
    clear
    for line in \
        "NAVI OS // SERIAL EXPERIMENTS LAIN" \
        "INITIALIZING WIRED CONNECTION ..." \
        "PROTOCOL: $label" \
        "MEMORY CHECK ................ OK" \
        "IDENTITY VERIFICATION ....... $label"
        set_color "$c"; printf "  %s\n" "$line"
        set_color normal
        sleep 0.08
    end
    set_color "$g"; printf "  CONNECTED: %s\n" "$quote"
    set_color "$p"
    echo "  USER ID: "(whoami)"@"(hostname -s)
    echo "  READY."
    echo "  > _"
    set_color normal
end

function lainrain -d "Matrix / Wired rain in the active layer color"
    set -l c (jq -r '.palette.blue' (lain-layer-json))
    set -l col cyan
    switch $c
        case '#d*' '#e*' '#f*'; set col magenta
        case '#9a*' '#a*' '#b*' '#c*' '#8b*' '#8c*' '#8e*' '#8f*'; set col cyan
        case '#7*' '#8*'; set col green
    end
    cmatrix -C $col -b $argv
end

function lainwave -d "Animated Wired glitch wave in terminal"
    set -l c (jq -r '.palette.blue' (lain-layer-json))
    for i in (seq 1 48)
        set_color "$c"
        printf "  %s\r" (string repeat -n (math 4 + (math "round(24 + 20*sin($i/4))")) "━")
        sleep 0.04
    end
    set_color normal; echo
end

function laintravel -d "Wired express train easter egg"
    sl $argv
end

function lainaqua -d "Ascii aquarium easter egg"
    asciiquarium $argv
end

function lainwelcome -d "NAVI welcome dashboard (LainOS-style)"
    ~/.local/bin/lain-welcome $argv
end

function fish_greeting -d "NAVI layer greeting for new terminals"
    set -l f ~/.local/state/serpantinum/lain-greeting
    if not test -f $f
        echo
        return
    end
    set -l d (cat $f 2>/dev/null)
    if test (count $d) -lt 8
        echo
        return
    end
    set -l num $d[1]
    set -l title $d[2]
    set -l quote $d[4]
    set -l blue $d[5]
    set -l pink $d[6]
    set -l yellow $d[7]
    set -l green $d[8]
    echo
    set_color $blue
    printf ' ┌─ NAVI '
    set_color $pink
    printf '// LAYER:%s %s' $num $title
    set_color $yellow
    printf '   //   PRESENT DAY . PRESENT TIME\n'
    set_color $blue
    printf ' │  '
    set_color $pink
    printf '%s\n' $quote
    set_color $green
    printf ' └─ '
    set_color $blue
    printf '>_'
    set_color normal
    echo
end
