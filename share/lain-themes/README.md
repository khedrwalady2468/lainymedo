# Lain Themes — Serial Experiments Lain `LAYER` suites

نظام ثيمات كامل لـ **Niri + Serpantinum** على شكل Serial Experiments Lain:
١٣ لِير (حلقة لكل لِير) لكل واحدة باليتة وألوان وخطوط وخلفيات وموسيقى وأصوات
وشاشة قفل وصفحة SDDM وثيمات تطبيقات مستقلة.

الستايل الأساسي: سماوي/أزرق قديم (antique cyan) مع كريمي وردي داكن (pink) وأصفر
عتيق، خطوط بكسل حديثة: **`Pixelify Sans Bold`** للعناوين، **`Departure Mono`**
للنصوص والتيرمنال، **`Silkscreen Bold`** للبطاقات والشارات. صور أنمي بكسلية/عالية
الجودة، وإحساس CRT قديم. الصور مولّدة/مجمّعة من مصادر مجتمع LainOS / Fauux /
OmniDisplay ومجموعة `hq/` المنسّقة؛ ملفات المصادر `anime-stills/` و`ref/` مش
مرفوعة في الريبو. الحقوق في `ASSETS.md`.

## الأوامر

| الأمر | الوظيفة |
| --- | --- |
| `lain-theme list` | كل الـ ١٣ لِير + الاقتباس الأساسي، وعلامة `*` على الحالي |
| `lain-theme status` | معلومات اللِير الحالي (اسم، اقتباس، باليتة، خلفية، موسيقى) |
| `lain-theme switch layer-07` | تفعيل كل حزمة اللِير (ألوان، خلفيات، تطبيقات، حالة، صوت) — مايلمسش SDDM |
| `lain-theme next` / `prev` / `random` | تنقّل بين اللِيرات |
| `lain-theme picker` / `lain-layers` | فتح منتقي الـ LAYER المكدّس (أو `Super+Alt+T`) |
| `lain-theme fetch` | Fastfetch بهوية اللِير الحالي |
| `lain-welcome` (أو `lainwelcome` في fish) | لوحة NAVI ترحيبية + أوامر سريعة |
| `lain-splash` | شاشة بداية "present day ... present time" + صوت الحلقة الحقيقية ثم تعريف اللِير (تعمل تلقائياً) |
| `lain-voice <cue>` | أصوات NAVI (piper TTS): `layer` · `os-ready` · `lock` · `unlock` · `process-start` · `say "..."` |
| `lainymedo` | هوية Niri الخاصة بلاين: `lainymedo status` · `validate` · `version` (تشغيل/تحكم Niri عادي) |
| `lain-grub-install [--dry-run\|--uninstall]` | تثبيت/إزالة ثيم GRUB المجهّز (`grub/lainymedo`) بأمان (backup) — يحتاج sudo |
| `lain-sddm-install [--layer layer-NN\|--dry-run\|--uninstall]` | تثبيت ثيم SDDM في مجلد مستقل `/usr/share/sddm/themes/lainymedo/` (مايلمسش `ii-pixel`) — يحتاج sudo |
| `lain-doctor` أو `lain-theme doctor` | فحص شامل: الحالة، النيري، Serpantinum، الخطوط، الأصوات (صحة `present-day.wav` والـ 48 kHz)، الخلفيات، التطبيقات، SDDM، GRUB |
| `lain-wired [--ambient]` | فتح NAVI-07X Wired Console أو Wired Ambient screensaver |
| `lain-letters [next\|N\|list\|status\|manual]` | DEAD LETTER OFFICE: 28 رسالة/نعي/محضر غير قابلة للتسليم، رسالة كل ليلة + NAVI margin notes؛ `--voice` للقراءة بصوت NAVI |
| `lain-off` / `lain-on` | سكوت كامل لكل طبقات Lain (صوت/CRT/موسيقى/تدوير/overlays) والرجوع زي ما كانوا |
| `lain-lock [--static\|--reauth\|--freeze]` | قفل الشاشة عبر Serpantinum مع fallback لـ swaylock |
| `lain-theme crt on/off/toggle` | تشغيل/إيقاف فلتر CRT العام فوراً |
| `lain-theme voice on/off/toggle` | كتم/تشغيل أصوات NAVI فوراً |
| `lain-voice say "text"` | نطق أي جملة بصوت NAVI (piper TTS محلي دائم في `~/.local/share/lain-voice`) |

### اختصارات Niri

- `Super+Alt+T` — منتقي الـ LAYER (على كل الشاشات معاً)
- `Super+Alt+M` — تشغيل/إيقاف الموسيقى المحيطة (mpv loop)
- `Super+Alt+N` — صوت إشعار اللِير الحالي
- `Super+Alt+W` / `Super+Alt+Shift+W` — الخلفية التالية/السابقة
  (التبديل التلقائي كل ١٥ دقيقة اختياري: `--with-wallpaper-rotation` أو `systemctl --user enable --now lain-wallpaper-rotate.timer`)
- `Super+Alt+C` — تشغيل/إيقاف CRT scanline overlay
- `Super+Alt+V` — نطق اسم اللِير الحالي بصوت NAVI
- `Super+Alt+Shift+V` — كتم/تشغيل أصوات NAVI
- `Super+Alt+Shift+T` — Layer عشوائي
- `Super+Alt+G` / `Super+Alt+Shift+G` — Wired Console / Wired Ambient
- `Super+Alt+Shift+E` — مكتب الرسائل الميتة (`lain-letters`) في Kitty
- `Super+Alt+Shift+L` — `lain-off` (سكوت كامل؛ الرجوع `lain-on`)
- `Super+Alt+P` — btop (`lain-console`)، و`Super+Shift+N` — `lain-doctor`
- `Super+L` / `Super+Alt+X` / زر الطاقة — قفل الشاشة (`lain-lock`)

### اختصارات المنتقي

- `↑` `↓` `←` `→` أو عجلة الماوس: التنقل
- `Enter` أو دبل-كليك: تفعيل اللِير المحدد
- `Esc`: خروج بدون تغيير
- المرور على القائمة اليسرى أو الكليك يحدد اللِير أيضاً

### أوامر fish الإضافية (auto-loaded من `conf.d/lain-effects.fish`)

`lainfetch` · `lainlayers` · `lainlayer` · `lainquotes` · `lainboot` ·
`lainrain` · `lainwave` · `laintravel` · `lainaqua` · `lainwelcome` ·
`fish_greeting` (تلقائي عند فتح تيرمنال جديد ويعرض اللِير الحالي واقتباسه)

## بنية اللِير

```
~/.local/share/lain-themes/
├── layers.json              # فهرس الـ ١٣ لير (preview, accent, quotes...)
├── LayerPicker.qml          # منتقي الـ LAYERS (Quickshell)
├── PresentDaySplash.qml     # شاشة البداية (Quickshell)
├── NaviWired.qml            # NAVI-07X Wired Console (Quickshell)
├── WiredAmbient.qml         # Wired Ambient screensaver (Quickshell)
├── story/                   # DEAD LETTER OFFICE: week-01..04.json + manual.md
├── layer-01 … layer-13/
│   ├── theme.json           # label/palette/niri/sddm/music/quotes...
│   ├── sddm-Main.qml        # قالب SDDM مستقل للِير (يُثبّت عبر lain-sddm-install)
│   ├── wallpapers/
│   │   ├── layer-XX-01-1920x1080.png   # خلفية سطح المكتب (نص مطبوع)
│   │   ├── layer-XX-01-1600x900.png
│   │   ├── layer-XX-02-1920x1080.png
│   │   ├── layer-XX-02-1600x900.png
│   │   ├── art-1920x1080.png           # فن نظيف بدون نص (Splash/Picker)
│   │   └── art-1600x900.png
│   └── apps/                # نسخ محفوظة من ثيمات التطبيقات لكل لير
└── brave-theme-current/     # إكستنشن ثيم Brave (MV3) — يُحدَّث مع كل لير
```

## ما الذي يغيّره `lain-theme switch`؟

- **Serpantinum**: `settings.json` (preset، ألوان، خط Departure Mono، زوايا 0،
  شفافية 90% + blur، ثيم شاشة القفل `lainTheme`، مفاتيح `crt`/`voice`، صوت
  الإشعارات الخاص باللِير، مجلد الخلفيات).
- **واجهة Serpantinum نفسها (Lain shell skin)**:
  - شريط علوي/جانبي وسفلي بإطار NAVI (rails + corner ticks) وخطوط Lain.
  - وجه شريط جديد `L//12  LANDSCAPE` (`bar/faces/lain/LainFace.qml`) يفتح تبويب Lain.
  - تبويب **Lain** جديد في Settings: تبديل CRT/Voice، ١٣ لِير، random/next/prev/reload، تشخيص `lain-theme status`.
  - Overlay CRT عام (`LainCrt.qml`): scanlines + vignette على كل الشاشات (يتحكم به `lainTheme.crt`).
  - Launcher وDock وSideBar وPopup والإشعارات وOSD وSystemPanel وLockScreen كلها بإطار لون `lainBlue` وزوايا صفر.
  - خطوط كل QML موحّدة على `ThemeBackend.fontFamily` / `iconFont` (بدل Iosevka/JetBrains).
- **Niri**: خلفية/فوكس-رينج/تاب-إنديكيتور/أوفرفيو داخل بلوكات `// LAIN:*` ثم
  `niri validate` قبل الاستبدال و`load-config-file`.
- **Matugen**: يحدّث `~/.config/kitty/colors.conf` و`cava` و`fastfetch`
  (القالب `templates/fastfetch.jsonc.template`).
- **الطرفيات**: kitty (Departure Mono 15، شفافية 0.82 + blur، scanlines، مؤشر
  شعاع مع trail، تبويبات NAVI powerline)، Alacritty (Departure Mono 14)، foot
  (Departure Mono 13).
- **التطبيقات**: btop، zathura، rofi (Departure Mono 12)، mako (12)، dunst (11)،
  yazi، lazygit، starship (NAVI prompt + شارة `L01`..`L13`)، Vesktop/Vencord
  QuickCSS (+ خطوط Discord)، Obsidian snippet (ألوان + خطوط، يُفعَّل تلقائياً في
  `appearance.json`)، Qt5/Qt6 color scheme (Departure Mono 12)، GTK3/GTK4
  (`gtk.css` + `colors.css` + Departure Mono 12 + مؤشر Bibata).
- **fish**: `conf.d/lain-colors.fish` (ألوان الصياغة) + `lain-colors` وملف
  الترحيب `~/.local/state/serpantinum/lain-greeting`.
- **Brave**: `brave-theme-current/manifest.json` (يحتاج تحميل مرة واحدة كـ
  unpacked extension).
- **SDDM**: تثبيت مستقل عبر `lain-sddm-install` إلى `/usr/share/sddm/themes/lainymedo/` (مع خطوط وخلفية خاصة)، ومايلمسش `ii-pixel`
  (الملف مملوك للمستخدم، بدون sudo) — محمّل بخطوط Pixelify Sans / Departure Mono
  / Silkscreen عبر FontLoader.
- **GRUB**: `grub/lainymedo` يُحدَّث تلقائياً بخلفية اللِير واقتباسه؛ التثبيت النظامي
  عبر `lain-grub-install` (sudo).
- **الشاشة/الصوت/الخلفية**: خلفيات كل الشاشات (`lain-wallpaper-rotate set 1`)،
  إعادة تشغيل `lain-ambient.service` (لو مفعّلة)، صوت الإشعار، ثم إعادة تحميل Serpantinum
  في الخلفية مع إشعار `notify-send`.
- **ملفات الحالة** في `~/.local/state/serpantinum/`:
  - `lain-layer` — معرّف اللِير النشط
  - `lain-splash.json` — وصف شاشة البداية (خلفية art + label + quote + ألوان)
  - `lain-greeting` — سطور ترحيب fish
  - `lain-wallpaper-index.txt` — رقم الخلفية الحالية

## إعدادات لمرة واحدة (يدوية)

- **Brave**: افتح `brave://extensions` → Developer mode → Load unpacked →
  اختر `~/.local/share/lain-themes/brave-theme-current`. بعدها أي `lain-theme
  switch` يغيّر ألوان الإكستنشن (قد تحتاج إعادة تحميل الإكستنشن/المتصفح).
- **الخطوط**: الخطوط في `~/.local/share/fonts/lain/` (`PixelifySans-Bold.ttf`،
  `DepartureMono-Regular.otf`، `Silkscreen-Bold.ttf`، `Silkscreen-Regular.ttf`)
  مع نسخ في `assets/fonts/`. SDDM يحمّلها عبر `FontLoader` داخل `Main.qml`،
  فلا تحتاج تثبيت نظامي (ولا يوجد sudo لتركيب خطوط في `/usr/share/fonts`).
  (VT323 وShareTechMono باقيان كاحتياط قديم فقط.)
- **المؤشر**: `Bibata-Modern-Ice` حجم 24 مضبوط في Niri وGTK settings.
- **الـ LAYERS 02–06 و08**: لا توجد صور حلقات أصلية لها في `anime-stills/`،
  فالـ builder يستخدم صوراً بديلة من نفس المجموعة (يبقى الشكل متناسقاً).
- **الخلفيات عالية الجودة**: `hq/` فيه ٢٧ خلفية (1920x1080 + 1600x900) من LainOS /
  Fauux / OmniDisplay، و`lain-wallpaper-rotate` يدوّر حزمة HQ افتراضياً (`--all`
  يضيف خلفيات اللِير).
- **GRUB**: لا يوجد sudo تلقائي؛ الثيم مجهّز في `grub/lainymedo` ويُثبّت بـ
  `lain-grub-install`.
- **اختبار سريع بدون صوت**: `LAIN_THEME_QUIET=1 lain-theme switch layer-NN` يبدّل
  اللِير ويعيد تحميل الواجهة بدون إشعارات/أصوات/إعادة تشغيل الموسيقى.
- **أصوات القفل**: `lain-voice lock` عند القفل و`unlock` عند فتح القفل مربوطين
  داخل `Lock.qml` (وتحترم مفتاح `lainTheme.voice`)، وشاشة القفل معاد تصميمها
  سريعة/ثابتة مع `lain-lock` كغلاف + fallback لـ swaylock.
- **lainymedo**: لا يزال يشغّل Niri 26.04 نفسه (`.dmrc` يبقى `Session=niri`)،
  والغلاف يضيف هوية `LAIN_DESKTOP=lainymedo` وملف جلسة في
  `~/.local/share/wayland-sessions/lainymedo.desktop`.

## إعادة البناء

```bash
~/.local/bin/lain-themes-build.py      # يبني الـ ١٣ لير + الجداريات + SDDM + layers.json
~/.local/bin/lain-theme switch layer-01 # يطبّق حزمة اللِير الحالي (بعد أي تعديل)
~/.local/bin/lain-theme-apps.py layer-01 # يعيد توليد ثيمات التطبيقات فقط
```

- `lain-themes-build.py` يولّد أيضاً `art-1920x1080.png` و`art-1600x900.png`
  (فن نظيف بدون كتابة) ويستخدمهما المنتقي وSplash، بينما خلفيات سطح المكتب
  تحتفظ بالنص المطبوع (العنوان/الاقتباس/`CLOSE THE WORLD, OPEN THE NEXT`).
- المنطق القديم محفوظ في `~/backups/pre-polish-2/` وبقية النسخ الاحتياطية.

## تنبيهات معروفة

- قائمة `quickshell.log` قد تحتوي تحذيرات من وحدات Serpantinum الأصلية
  (MprisController / art_fetch.sh مع صور base64 كبيرة) — غير مرتبطة بثيمات Lain.
- بعض تطبيقات GTK التي لا تحترم ألوان الثيم الحالي قد تحتاج تفعيل dark mode
  أو إعادة تشغيل بعد التبديل (Serpantinum يعيد تحميل نفسه تلقائياً).
- إشعارات سطح المكتب تستخدم Serpantinum، وملفات mako/dunst محدّثة أيضاً لأي
  استخدام مستقل.

## إلهام

مستوحى من أسلوب مجتمع [The-LainOS-Project](https://github.com/The-LainOS-Project)
(فكرة برنامج الترحيب في `LainOS-welcome`، وتسمية `PROTOCOL 7`)، مع إعادة بناء
كاملة تناسب Niri وSerpantinum و١٣ لِير من الأنمي.


## تحديث واجهة Lain (2026-12-30)

- خطوط جديدة: Pixelify Sans Bold / Departure Mono / Silkscreen Bold في كل الواجهات
  والطرفيات وSDDM والمنتقي.
- صوت بداية أصلي: `present-day.wav` (مولّد محليًا بـ Piper TTS، مش مقصوص من الأنمي) مع splash، ثم صوت الحلقة
  الحالية. ١٩ ملف صوتي في `assets/sounds/lain/voice/` (١٣ لِير + 6 أوامر نظام)
  عبر `lain-voice`، ومربوطة بالـ splash وبتبديل اللِير.
- سكين كامل لـ Serpantinum: TopBar/SideBar/Launcher/Dock/Guide/Notifications/OSD/
  SystemPanel/LockScreen + شريط `L//12` + تبويب Lain + CRT overlay.
- سكربت `lain-theme-apps.py` يضبط الآن Alacritty وObsidian وVesktop والخطوط كاملة.
- ٢٢ خلفية HQ في `hq/` + GRUB stage + `lainymedo` (وصلت لـ ٢٧ في تحديث 2026-12-31).

### تحديث 2026-12-31 (ما بعد Antigravity)
- ٥ خلفيات HQ جديدة (`hq-23`..`hq-27`) من Fauux وLainOS + تحديث `hq/index.json` لـ ٢٧ عنصر.
- إصلاح إعادة إنتاج صوت البداية: `present-day.wav` صوت أصلي 4.32 ثانية 48 kHz stereo (Piper TTS محلي، مش مقطع أنمي)، `lain-splash` ينتظر PipeWire ثم يشغّل الصوت ويتبعه صوت الـ Layer، ونص `present time` يظهر متزامناً عند 0.63.
- SFX رئيسية remastered 48 kHz stereo + ربط ١٢ من أصوات Serpantinum بها + نسخ كل Layer، و`layer_sfx` يحدّث النسخ دائماً.
- NAVI Wired Console (`NaviWired.qml`) وWired Ambient (`WiredAmbient.qml`) + `lain-wired`.
- شاشة قفل Copland OS جديدة سريعة وثابتة + `lain-lock` wrapper مع fallback لـ swaylock.
- قالب SDDM Copland OS v1.3.0 (metadata 2.0 / Qt 6) مع `scanlines.png` واختيار HQ لكل Layer.
- `lain-theme` يضيف marker على ملفات التطبيقات المولدة، `lain-ambient-start` يفضّل OST الكامل، `lain-wallpaper-rotate` يدوّر HQ افتراضياً.
- دمج تعديلات Niri الحية (recent-windows switcher، قواعد النوافذ/الطبقات، اختصارات جديدة) مع إصلاح `Alt+Tab` المكرر وقاعدة `wallpaper-bg`.
- `lain-doctor` اتوسّع: صحة صوت `present-day.wav`، 48 kHz لملفات lain، تميّز أصوات الـ Layers، ٢٧ HQ، سكربتات/واجهات جديدة.

### تحديث الفحص والإضافات (2026-12-30)
- `lain-doctor`: ٦٦ فحص (كلها OK ما عدا تحذير sudo لـ GRUB).
- اختُبر تبديل الـ ١٣ لِير كلها + reload نظيف ١٤ مرة بدون أخطاء QML.
- اختُبر المنتقي (فتح/لقطة/Esc)، شاشة البداية (توقيت الصوت: present-day ثم صوت اللِير)،
  تدوير الخلفيات، lainfetch، lain-welcome، والطرفيات/التطبيقات.
- أُضيفت مفاتيح `Super+Alt+C` / `Super+Alt+V` / `Super+Alt+Shift+V`، وأوامر
  `crt`/`voice`، و`LAIN_THEME_QUIET=1`، ونقل piper TTS إلى `~/.local/share/lain-voice`.
