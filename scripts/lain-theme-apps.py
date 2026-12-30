#!/usr/bin/env python3
import json, os, re, glob, sys
HOME=os.path.expanduser('~')
ROOT=f'{HOME}/.local/share/lain-themes'
tid=sys.argv[1] if len(sys.argv)>1 else (open(f'{HOME}/.local/state/serpantinum/lain-layer').read().strip())
data=json.load(open(f'{ROOT}/{tid}/theme.json'))
p=data['palette']

def hexrgb(h): h=h.lstrip('#'); return tuple(int(h[i:i+2],16) for i in (0,2,4))

# btop
btop=f"{HOME}/.config/btop/themes/lain-active.theme"
os.makedirs(os.path.dirname(btop),exist_ok=True)
open(btop,'w').write(f"""# Lain {data['label']}
theme[main_bg]="{p['base']}"
theme[main_fg]="{p['text']}"
theme[title]="{p['blue']}"
theme[hi_fg]="{p['pink']}"
theme[selected_bg]="{p['surface1']}"
theme[selected_fg]="{p['blue']}"
theme[inactive_fg]="{p['overlay0']}"
theme[graph_text]="{p['subtext0']}"
theme[meter_bg]="{p['surface0']}"
theme[proc_misc]="{p['blue']}"
theme[cpu_box]="{p['blue']}"
theme[mem_box]="{p['green']}"
theme[net_box]="{p['pink']}"
theme[proc_box]="{p['yellow']}"
theme[div_line]="{p['surface2']}"
theme[temp_start]="{p['green']}"
theme[temp_mid]="{p['yellow']}"
theme[temp_end]="{p['red']}"
theme[cpu_start]="{p['blue']}"
theme[cpu_mid]="{p['green']}"
theme[cpu_end]="{p['pink']}"
theme[free_start]="{p['blue']}"
theme[free_mid]="{p['green']}"
theme[free_end]="{p['teal']}"
theme[cached_start]="{p['sapphire']}"
theme[cached_mid]="{p['blue']}"
theme[cached_end]="{p['pink']}"
theme[available_start]="{p['yellow']}"
theme[available_mid]="{p['peach']}"
theme[available_end]="{p['red']}"
theme[used_start]="{p['green']}"
theme[used_mid]="{p['blue']}"
theme[used_end]="{p['pink']}"
theme[download_start]="{p['blue']}"
theme[download_mid]="{p['teal']}"
theme[download_end]="{p['green']}"
theme[upload_start]="{p['pink']}"
theme[upload_mid]="{p['red']}"
theme[upload_end]="{p['red']}"
theme[process_start]="{p['blue']}"
theme[process_mid]="{p['green']}"
theme[process_end]="{p['pink']}"
""")
btopconf=f"{HOME}/.config/btop/btop.conf"
if os.path.exists(btopconf):
    bc=open(btopconf).read()
    bc2=re.sub(r'^color_theme\s*=.*$','color_theme = "lain-active"',bc,flags=re.M)
    if bc2!=bc: open(btopconf,'w').write(bc2)

# zathura
os.makedirs(f"{HOME}/.config/zathura",exist_ok=True)
open(f"{HOME}/.config/zathura/zathurarc",'w').write(f"""set default-bg "{p['base']}"
set default-fg "{p['text']}"
set statusbar-bg "{p['mantle']}"
set statusbar-fg "{p['blue']}"
set inputbar-bg "{p['surface0']}"
set inputbar-fg "{p['text']}"
set notification-bg "{p['surface0']}"
set notification-fg "{p['blue']}"
set notification-error-bg "{p['red']}"
set notification-error-fg "{p['crust']}"
set notification-warning-bg "{p['yellow']}"
set notification-warning-fg "{p['crust']}"
set highlight-color "{p['blue']}"
set highlight-active-color "{p['pink']}"
set completion-bg "{p['surface0']}"
set completion-fg "{p['text']}"
set completion-highlight-bg "{p['blue']}"
set completion-highlight-fg "{p['crust']}"
set recolor-lightcolor "{p['base']}"
set recolor-darkcolor "{p['text']}"
set recolor true
set font "Departure Mono 12"
""")

# rofi
os.makedirs(f"{HOME}/.config/rofi",exist_ok=True)
open(f"{HOME}/.config/rofi/lain-theme.rasi",'w').write("""* {
  bg: %s;
  bg-dark: %s;
  bg-alt: %s;
  fg: %s;
  fg-alt: %s;
  accent: %s;
  pink: %s;
  yellow: %s;
  urgent: %s;
  background-color: transparent;
  text-color: @fg;
  font: "Departure Mono 12";
}
window { width: 34%%; location: center; background-color: @bg; border: 2px; border-color: @accent; padding: 12px; children: [inputbar, message, listview]; }
inputbar { background-color: @bg-dark; border: 1px; border-color: @accent; padding: 8px; children: [prompt, entry]; }
prompt { text-color: @accent; padding: 0 10px 0 4px; }
entry { text-color: @fg; background-color: transparent; }
listview { lines: 10; spacing: 4px; columns: 1; background-color: @bg-dark; padding: 6px; border: 1px; border-color: @accent; }
element { padding: 6px 8px; }
element normal.normal { background-color: transparent; text-color: @fg; }
element selected.normal { background-color: @accent; text-color: @bg-dark; }
element selected.active { background-color: @accent; text-color: @bg-dark; }
element selected.urgent { background-color: @urgent; text-color: @bg-dark; }
element-text { text-color: inherit; background-color: transparent; }
element-text selected { text-color: @bg-dark; }
message { background-color: @bg-alt; text-color: @pink; }
""" % (p['base'],p['crust'],p['surface0'],p['text'],p['subtext0'],p['blue'],p['pink'],p['yellow'],p['red']))
rofi_cfg=f"{HOME}/.config/rofi/config.rasi"
bak=rofi_cfg+'.bak-pre-lain'
if os.path.exists(rofi_cfg) and not os.path.exists(bak):
    old=open(rofi_cfg).read()
    if 'lain-theme.rasi' not in old:
        import shutil as _sh; _sh.copy2(rofi_cfg,bak)
open(rofi_cfg,'w').write('''configuration {
  display-drun: "APPS";
  display-run: "CMD";
  display-window: "WIN";
}
@theme "~/.config/rofi/lain-theme.rasi"
''')

# fish syntax colors (fish reads these globals at startup)
os.makedirs(f"{HOME}/.config/fish/conf.d",exist_ok=True)
fish_colors=f"{HOME}/.config/fish/conf.d/lain-colors.fish"
open(fish_colors,'w').write(f"""# Lain {data['label']} — generated by lain-theme-apps.py
set -g fish_color_normal {p['text'].lstrip('#')}
set -g fish_color_command {p['blue'].lstrip('#')}
set -g fish_color_keyword {p['pink'].lstrip('#')}
set -g fish_color_quote {p['yellow'].lstrip('#')}
set -g fish_color_redirection {p['teal'].lstrip('#')}
set -g fish_color_end {p['green'].lstrip('#')}
set -g fish_color_error {p['red'].lstrip('#')}
set -g fish_color_param {p['blue'].lstrip('#')}
set -g fish_color_comment {p['overlay0'].lstrip('#')}
set -g fish_color_selection --background={p['surface1'].lstrip('#')}
set -g fish_color_search_match --background={p['surface1'].lstrip('#')}
set -g fish_color_operator {p['teal'].lstrip('#')}
set -g fish_color_escape {p['pink'].lstrip('#')}
set -g fish_color_autosuggestion {p['overlay0'].lstrip('#')}
set -g fish_color_cwd {p['blue'].lstrip('#')}
set -g fish_color_cwd_root {p['red'].lstrip('#')}
set -g fish_color_user {p['pink'].lstrip('#')}
set -g fish_color_host {p['blue'].lstrip('#')}
set -g fish_color_host_remote {p['yellow'].lstrip('#')}
set -g fish_color_status {p['red'].lstrip('#')}
set -g fish_color_cancel {p['pink'].lstrip('#')}
set -g fish_color_valid_path --underline
set -g fish_color_history_current --bold
""")

# mako
os.makedirs(f"{HOME}/.config/mako",exist_ok=True)
open(f"{HOME}/.config/mako/config",'w').write(f"""background-color={p['surface0']}
text-color={p['text']}
border-color={p['blue']}
progress-color=over {p['blue']}
font=Departure Mono 12
border-size=2
border-radius=2
default-timeout=5000
width=380
height=110
padding=12
margin=10
""")

# dunst
os.makedirs(f"{HOME}/.config/dunst",exist_ok=True)
open(f"{HOME}/.config/dunst/dunstrc",'w').write(f"""[global]
font = Departure Mono 12
width = 380
height = 110
origin = top-right
offset = 12x12
frame_width = 2
frame_color = "{p['blue']}"
separator_color = frame
corner_radius = 2
padding = 14
horizontal_padding = 14
gap_size = 6
highlight = "{p['blue']}"
[urgency_low]
background = "{p['base']}"
foreground = "{p['subtext0']}"
[urgency_normal]
background = "{p['surface0']}"
foreground = "{p['text']}"
[urgency_critical]
background = "{p['red']}"
foreground = "{p['crust']}"
frame_color = "{p['pink']}"
""")

# alacritty
os.makedirs(f"{HOME}/.config/alacritty",exist_ok=True)
open(f"{HOME}/.config/alacritty/lain-colors.toml",'w').write(f"""[colors.primary]
background = "{p['base']}"
foreground = "{p['text']}"
[colors.normal]
black = "{p['surface1']}"
red = "{p['red']}"
green = "{p['green']}"
yellow = "{p['yellow']}"
blue = "{p['blue']}"
magenta = "{p['pink']}"
cyan = "{p['teal']}"
white = "{p['subtext0']}"
[colors.bright]
black = "{p['overlay0']}"
red = "{p['red']}"
green = "{p['green']}"
yellow = "{p['yellow']}"
blue = "{p['sapphire']}"
magenta = "{p['pink']}"
cyan = "{p['teal']}"
white = "{p['text']}"
[colors.cursor]
cursor = "{p['blue']}"
text = "{p['crust']}"
[font]
size = 14.0
[font.normal]
family = "Departure Mono"
[window]
opacity = 0.84
padding = {{ x = 14, y = 12 }}
""")
alac=f"{HOME}/.config/alacritty/alacritty.toml"
if os.path.exists(alac):
    ac=open(alac).read()
    if 'lain-colors.toml' not in ac:
        ac='import = ["~/.config/alacritty/lain-colors.toml"]\n'+ac
    if re.search(r'(?m)^normal\.family\s*=.*$', ac):
        ac=re.sub(r'(?m)^normal\.family\s*=.*$', 'normal.family = "Departure Mono"', ac)
    for key in ('bold', 'italic', 'bold_italic'):
        pat=rf'(?m)^{key}\.family\s*=.*$'
        if re.search(pat, ac):
            ac=re.sub(pat, f'{key}.family = "Departure Mono"', ac)
        elif re.search(r'(?m)^normal\.family\s*=.*$', ac):
            ac=re.sub(r'(?m)^(normal\.family\s*=.*)$', rf'\1\n{key}.family = "Departure Mono"', ac, count=1)
        else:
            ac=ac.rstrip('\n')+f'\n{key}.family = "Departure Mono"\n'
    if re.search(r'(?m)^size\s*=.*$', ac):
        ac=re.sub(r'(?m)^size\s*=.*$', 'size = 14.0', ac, count=1)
    ac=re.sub(r'(?m)^normal\.style\s*=\s*"Bold"\s*$', '', ac)
    open(alac,'w').write(ac)
else:
    open(alac,'w').write('import = ["~/.config/alacritty/lain-colors.toml"]\n[font.normal]\nfamily = "Departure Mono"\n[font]\nsize = 14.0\n')

# foot
footc=f"{HOME}/.config/foot/foot.ini"
if os.path.exists(footc):
    fc=open(footc).read()
    fc=re.sub(r'^font=.*$','font=Departure Mono:size=13',fc,flags=re.M)
    fc=re.sub(r'^font-bold=.*$','font-bold=Departure Mono:size=13',fc,flags=re.M)
    fc=re.sub(r'^font-italic=.*$','font-italic=Departure Mono:size=13',fc,flags=re.M)
    fc=re.sub(r'^font-bold-italic=.*$','font-bold-italic=Departure Mono:size=13',fc,flags=re.M)
    if 'alpha=' in fc: fc=re.sub(r'^alpha=.*$','alpha=0.84',fc,flags=re.M)
    hc=lambda c: c.lstrip('#')
    foot_colors=f"""[colors-dark]
cursor={hc(p['blue'])} {hc(p['crust'])}
background={hc(p['base'])}
foreground={hc(p['text'])}
regular0={hc(p['surface1'])}
regular1={hc(p['red'])}
regular2={hc(p['green'])}
regular3={hc(p['yellow'])}
regular4={hc(p['blue'])}
regular5={hc(p['pink'])}
regular6={hc(p['teal'])}
regular7={hc(p['subtext0'])}
bright0={hc(p['overlay0'])}
bright1={hc(p['red'])}
bright2={hc(p['green'])}
bright3={hc(p['yellow'])}
bright4={hc(p['sapphire'])}
bright5={hc(p['pink'])}
bright6={hc(p['teal'])}
bright7={hc(p['text'])}
"""
    if re.search(r'(?m)^\[colors-dark\]', fc):
        fc=re.sub(r'(?ms)^\[colors-dark\].*?(?=^\[|\Z)', foot_colors, fc)
    elif re.search(r'(?m)^\[colors\]', fc):
        fc=re.sub(r'(?ms)^\[colors\].*?(?=^\[|\Z)', foot_colors, fc)
    else:
        fc=fc.rstrip('\n')+'\n\n'+foot_colors
    open(footc,'w').write(fc)

# yazi
os.makedirs(f"{HOME}/.config/yazi",exist_ok=True)
open(f"{HOME}/.config/yazi/theme.toml",'w').write(f"""[mgr]
cwd = {{ fg = "{p['blue']}" }}
hovered = {{ fg = "{p['crust']}", bg = "{p['blue']}" }}
preview_hovered = {{ underline = true }}
find_keyword = {{ fg = "{p['yellow']}", bold = true }}
find_position = {{ fg = "{p['pink']}" }}
marker_selected = {{ fg = "{p['green']}", bg = "{p['green']}" }}
marker_copied = {{ fg = "{p['yellow']}", bg = "{p['yellow']}" }}
marker_cut = {{ fg = "{p['red']}", bg = "{p['red']}" }}
tab_active = {{ fg = "{p['crust']}", bg = "{p['blue']}" }}
tab_inactive = {{ fg = "{p['text']}", bg = "{p['surface0']}" }}
border_style = {{ fg = "{p['blue']}" }}
[status]
separator_open = ""
separator_close = ""
mode_normal = {{ fg = "{p['crust']}", bg = "{p['blue']}", bold = true }}
mode_select = {{ fg = "{p['crust']}", bg = "{p['green']}", bold = true }}
mode_unset = {{ fg = "{p['crust']}", bg = "{p['pink']}", bold = true }}
[input]
border = {{ fg = "{p['blue']}" }}
value = {{ fg = "{p['text']}" }}
""")

# lazygit
lg=f"{HOME}/.config/lazygit/config.yml"
os.makedirs(os.path.dirname(lg),exist_ok=True)
open(lg,'w').write(f"""gui:
  theme:
    activeBorderColor:
      - "{p['blue']}"
      - bold
    inactiveBorderColor:
      - "{p['overlay0']}"
    optionsTextColor:
      - "{p['blue']}"
    selectedLineBgColor:
      - "{p['surface1']}"
    cherryPickedCommitBgColor:
      - "{p['surface0']}"
    cherryPickedCommitFgColor:
      - "{p['pink']}"
    unstagedChangesColor:
      - "{p['red']}"
    defaultFgColor:
      - "{p['text']}"
""")

# starship
star=f"{HOME}/.config/starship.toml"
starpal=f"""[palettes.lain]
crust = "{p['crust']}"
base = "{p['base']}"
text = "{p['text']}"
blue = "{p['blue']}"
green = "{p['green']}"
pink = "{p['pink']}"
yellow = "{p['yellow']}"
red = "{p['red']}"
teal = "{p['teal']}"
overlay = "{p['overlay0']}"
"""
if os.path.exists(star):
    sc=open(star).read()
    # a stray top-level palette line inside a table breaks starship; keep exactly one at the top
    sc=re.sub(r'(?m)^palette\s*=\s*"[^"]*"\s*\n?','',sc)
    if re.search(r'(?m)^\[palettes\.lain\]', sc):
        sc=re.sub(r'(?ms)^\[palettes\.lain\].*?(?=^\[|\Z)', starpal, sc)
    else:
        sc = sc.rstrip('\n') + '\n\n' + starpal
    sc = 'palette = "lain"\n' + sc.lstrip('\n')
    open(star,'w').write(sc)
else:
    open(star,'w').write('palette = "lain"\n\n'+starpal)

# Vesktop / Vencord / Discord QuickCSS
css = f"""/* Lain {data['label']} - auto theme */
.theme-dark, .theme-darker, .theme-midnight, .visual-refresh.theme-dark {{
  --background-primary: {p['base']} !important;
  --background-secondary: {p['mantle']} !important;
  --background-secondary-alt: {p['crust']} !important;
  --background-tertiary: {p['crust']} !important;
  --background-floating: {p['surface0']} !important;
  --background-modifier-hover: {p['surface1']} !important;
  --background-modifier-selected: {p['surface1']} !important;
  --channeltextarea-background: {p['surface0']} !important;
  --text-normal: {p['text']} !important;
  --text-muted: {p['subtext0']} !important;
  --header-primary: {p['blue']} !important;
  --header-secondary: {p['subtext0']} !important;
  --interactive-normal: {p['subtext0']} !important;
  --interactive-hover: {p['blue']} !important;
  --interactive-active: {p['blue']} !important;
  --brand-experiment: {p['blue']} !important;
  --brand-500: {p['blue']} !important;
  --status-danger: {p['pink']} !important;
  --scrollbar-auto-thumb: {p['surface2']} !important;
  --scrollbar-auto-track: {p['mantle']} !important;
  --font-primary: "Departure Mono", monospace !important;
  --font-display: "Pixelify Sans", "Departure Mono", sans-serif !important;
  --font-code: "Departure Mono", monospace !important;
}}
body, .appMount, .theme-dark {{ font-family: "Departure Mono", monospace; }}
"""
for qssdir in [f"{HOME}/.config/vesktop/settings", f"{HOME}/.config/Vencord/settings"]:
    if os.path.isdir(os.path.dirname(qssdir)):
        os.makedirs(qssdir, exist_ok=True)
        open(f"{qssdir}/quickCss.css",'w').write(css)

# Obsidian snippet
obs_snip = f"""/* Lain {data['label']} */
.theme-dark {{
  --background-primary: {p['base']};
  --background-secondary: {p['mantle']};
  --text-normal: {p['text']};
  --text-muted: {p['subtext0']};
  --text-accent: {p['blue']};
  --interactive-accent: {p['blue']};
  --h1-color: {p['blue']};
  --h2-color: {p['green']};
  --h3-color: {p['pink']};
  --link-color: {p['blue']};
  --link-external-color: {p['teal']};
  --font-text-theme: "Departure Mono";
  --font-interface-theme: "Departure Mono";
  --font-monospace-theme: "Departure Mono";
  --font-display: "Pixelify Sans";
}}
body, .markdown-preview-view, .workspace-tab-header, .nav-file-title, .menu, input, textarea {{
  font-family: "Departure Mono", monospace;
}}
.markdown-rendered h1, .markdown-rendered h2, .markdown-rendered h3, h1, h2, h3, .inline-title {{
  font-family: "Pixelify Sans", "Departure Mono", sans-serif;
  font-weight: 700;
  letter-spacing: 0.5px;
}}
"""
for obsdir in glob.glob(f"{HOME}/Documents/*/.obsidian") + glob.glob(f"{HOME}/*/.obsidian") + glob.glob(f"{HOME}/Documents/*/*/.obsidian"):
    try:
        snipdir=os.path.join(obsdir,'snippets')
        os.makedirs(snipdir, exist_ok=True)
        open(os.path.join(snipdir,'lain-theme.css'),'w').write(obs_snip)
        # enable the snippet in the vault's appearance.json (merge, never clobber)
        app=os.path.join(obsdir,'appearance.json')
        ad=json.load(open(app)) if os.path.exists(app) else {}
        sn=ad.setdefault('enabledCssSnippets',[])
        if 'lain-theme' not in sn:
            sn.append('lain-theme')
            json.dump(ad,open(app,'w'),indent=2)
    except Exception:
        pass
open(f"{ROOT}/obsidian-lain-snippet.css",'w').write(obs_snip)

# qt6ct
qt6=f"{HOME}/.config/qt6ct/colors/lain.conf"
os.makedirs(os.path.dirname(qt6),exist_ok=True)
open(qt6,'w').write(f"""[ColorScheme]
active_colors={p['text']}, {p['surface0']}, {p['surface1']}, {p['surface0']}, {p['base']}, {p['overlay0']}, {p['text']}, {p['text']}, {p['text']}, {p['base']}, {p['mantle']}, {p['crust']}, {p['blue']}, {p['crust']}, {p['blue']}, {p['pink']}, {p['surface0']}, {p['crust']}, {p['surface0']}, {p['text']}, {p['subtext0']}
inactive_colors={p['subtext0']}, {p['surface0']}, {p['surface1']}, {p['surface0']}, {p['base']}, {p['overlay0']}, {p['subtext0']}, {p['subtext0']}, {p['subtext0']}, {p['base']}, {p['mantle']}, {p['crust']}, {p['surface2']}, {p['subtext0']}, {p['blue']}, {p['pink']}, {p['surface0']}, {p['crust']}, {p['surface0']}, {p['text']}, {p['subtext0']}
disabled_colors={p['overlay0']}, {p['surface0']}, {p['surface1']}, {p['surface0']}, {p['base']}, {p['overlay0']}, {p['overlay0']}, {p['overlay0']}, {p['overlay0']}, {p['base']}, {p['mantle']}, {p['crust']}, {p['surface1']}, {p['overlay0']}, {p['blue']}, {p['pink']}, {p['surface0']}, {p['crust']}, {p['surface0']}, {p['text']}, {p['subtext0']}
""")
qt6ct=f"{HOME}/.config/qt6ct/qt6ct.conf"
if os.path.exists(qt6ct):
    qc=open(qt6ct).read()
    if 'color_scheme_path=' in qc:
        qc=re.sub(r'^color_scheme_path=.*$','color_scheme_path='+qt6,qc,flags=re.M)
    else:
        qc=qc.replace('[Appearance]','[Appearance]\ncolor_scheme_path='+qt6,1)
    # also enforce font
    if 'fixed=' in qc:
        qc=re.sub(r'^fixed=.*$','fixed="Departure Mono,12,-1,5,400,0,0,0,0,0,0,0,0,0,0,1"',qc,flags=re.M)
    if 'general=' in qc:
        qc=re.sub(r'^general=.*$','general="Departure Mono,12,-1,5,400,0,0,0,0,0,0,0,0,0,0,1"',qc,flags=re.M)
    open(qt6ct,'w').write(qc)

# qt5ct
qt5=f"{HOME}/.config/qt5ct/colors/lain.conf"
os.makedirs(os.path.dirname(qt5),exist_ok=True)
open(qt5,'w').write(open(qt6).read())
qt5ct=f"{HOME}/.config/qt5ct/qt5ct.conf"
if os.path.exists(qt5ct):
    qc=open(qt5ct).read()
    if 'color_scheme_path=' in qc:
        qc=re.sub(r'^color_scheme_path=.*$','color_scheme_path='+qt5,qc,flags=re.M)
    open(qt5ct,'w').write(qc)


# save per-layer copies
layer_apps=f"{ROOT}/{tid}/apps"
os.makedirs(layer_apps,exist_ok=True)
import shutil
for src,name in [(btop,'btop.theme'), (f"{HOME}/.config/zathura/zathurarc",'zathurarc'), (f"{HOME}/.config/rofi/lain-theme.rasi",'rofi.rasi'), (f"{HOME}/.config/yazi/theme.toml",'yazi-theme.toml'), (f"{HOME}/.config/alacritty/lain-colors.toml",'alacritty.toml')]:
    try: shutil.copy(src, f"{layer_apps}/{name}")
    except: pass
# per-layer brave manifest copy
try:
    shutil.copy(f"{ROOT}/brave-theme-current/manifest.json", f"{layer_apps}/brave-manifest.json")
except: pass
print('apps themed')

