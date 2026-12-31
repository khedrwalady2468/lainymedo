# lainymedo

> **Serial Experiments Lain × Niri + Serpantinum**
> *Present day, present time.*

طبقة تخصيص (overlay) بطابع **Serial Experiments Lain** فوق واجهة **Niri 26.04** وشِل **Serpantinum (Quickshell)**: **13 Layer** (لِير لكل حلقة) كل واحد فيهم بـ palette وخطوط وخلفيات وثيم SDDM وquote للقفل وموسيقى وSFX وثيمات تطبيقات مستقلة، مع طبقة CRT، أصوات NAVI، شاشة بداية (Splash)، منتقي Layers، وتخصيص كامل للتطبيقات والطرفيات. الريبو بيحتوي نسخة معدّلة من شِل Serpantinum مع الـ assets المطلوبة (تحت AGPL-3.0).

<p align="center">
  <img src="screenshots/desktop.webp" alt="lainymedo desktop — Layer:12 LANDSCAPE" width="900">
</p>

<table>
  <tr>
    <td width="50%"><img src="screenshots/lain-guide.webp" alt="تبويب LAIN OS في Settings"></td>
    <td width="50%"><img src="screenshots/layer-picker.webp" alt="منتقي الـ 13 Layer"></td>
  </tr>
  <tr>
    <td align="center"><sub>تبويب LAIN OS في Settings</sub></td>
    <td align="center"><sub>منتقي الـ 13 Layer</sub></td>
  </tr>
</table>

<p align="center">
  <img src="screenshots/splash.webp" alt="Present Day splash" width="700">
  <br><sub>شاشة البداية مع صوت <code>present day, present time</code> ثم صوت الـ Layer</sub>
</p>

## لقطات من الشاشة

كل اللقطات دي من الشاشات الفعلية (1920×1080 و1600×900) بعد التثبيت؛ بيانات الشبكة في لقطة Network معمولها تمويه، ولقطة Clipboard مش منشورة لاحتوائها محتوى شخصي.

### الـ Shell والـ Panels

<table>
  <tr>
    <td width="50%"><img src="screenshots/panels/launcher.webp" alt="Launcher"></td>
    <td width="50%"><img src="screenshots/panels/wallpaper.webp" alt="Wallpaper picker"></td>
  </tr>
  <tr>
    <td width="50%"><img src="screenshots/panels/calendar.webp" alt="Calendar &amp; weather"></td>
    <td width="50%"><img src="screenshots/panels/music.webp" alt="Music player panel"></td>
  </tr>
  <tr>
    <td width="50%"><img src="screenshots/panels/system.webp" alt="System panel"></td>
    <td width="50%"><img src="screenshots/panels/network.webp" alt="Network panel"></td>
  </tr>
  <tr>
    <td width="50%"><img src="screenshots/panels/volume.webp" alt="Volume panel"></td>
    <td width="50%"><img src="screenshots/panels/notifications.webp" alt="Notification center"></td>
  </tr>
</table>

### الـ 13 Layer

<p align="center">
  <img src="screenshots/layers/overview.webp" alt="نظرة عامة على الـ 13 Layer" width="900">
</p>

<details>
<summary>لقطات الـ 13 Layer كاملة (1920×1080)</summary>
<table>
  <tr><td><img src="screenshots/layers/layer-01.webp" alt="Layer 01 WEIRD"></td><td><img src="screenshots/layers/layer-02.webp" alt="Layer 02 GIRLS"></td><td><img src="screenshots/layers/layer-03.webp" alt="Layer 03 PSYCHE"></td><td><img src="screenshots/layers/layer-04.webp" alt="Layer 04 RELIGION"></td></tr>
  <tr><td><img src="screenshots/layers/layer-05.webp" alt="Layer 05 DISTORTION"></td><td><img src="screenshots/layers/layer-06.webp" alt="Layer 06 KIDS"></td><td><img src="screenshots/layers/layer-07.webp" alt="Layer 07 SOCIETY"></td><td><img src="screenshots/layers/layer-08.webp" alt="Layer 08 RUMORS"></td></tr>
  <tr><td><img src="screenshots/layers/layer-09.webp" alt="Layer 09 PROTOCOL"></td><td><img src="screenshots/layers/layer-10.webp" alt="Layer 10 LOVE"></td><td><img src="screenshots/layers/layer-11.webp" alt="Layer 11 INFORNOGRAPHY"></td><td><img src="screenshots/layers/layer-12.webp" alt="Layer 12 LANDSCAPE"></td></tr>
  <tr><td><img src="screenshots/layers/layer-13.webp" alt="Layer 13 EGO"></td></tr>
</table>
</details>

### تطبيقات وشاشات تانية

<table>
  <tr>
    <td width="50%"><img src="screenshots/terminal.webp" alt="Kitty terminal themed"></td>
    <td width="50%"><img src="screenshots/files.webp" alt="Nautilus themed"></td>
  </tr>
  <tr>
    <td width="50%"><img src="screenshots/sddm.webp" alt="SDDM login theme"></td>
    <td width="50%"><img src="screenshots/dual-screen-right.webp" alt="الشاشة التانية DP-3"></td>
  </tr>
</table>

---

## المميزات

- **13 LAYER suite** كاملة: كل Layer فيه palette خاصة (أزرق/سماوي عتيق مع كريمي ووردي)، خطوط Pixel، خلفيات بمقاسين 1920×1080 و1600×900، ثيم SDDM خاص، quote للقفل، SFX، موسيقى خلفية، وثيمات تطبيقات.
- **هوية laynymedo**: wrapper للنيري (`lainymedo`) + ملف جلسة Wayland + متغيرات `LAIN_DESKTOP` / `LAIN_SHELL` / `LAIN_THEME_DIR` + رأس config مخصص، مع إبقاء `.dmrc` على `Session=niri` لضمان جلسة تعمل دائمًا.
- **واجهة Serpantinum بطابع Lain**: TopBar / SideBar / Launcher / Dock / OSD / System Panel / Notifications / Lock Screen / Guide Popup مضاف لهم حدود وrails وcorner ticks وألوان الـ Layer الحالية، وتبويب **LAIN OS** جديد في Settings فيه الـ 13 Layer + تبديل CRT/Voice + تشخيصات.
- **Lain Face** في البار: شارة `L//NN` للـ Layer الحالي، عرض متجاوب (تخفي العمود الفرعي لو الشاشة ضيقة)، الضغط عليها يفتح إعدادات Lain، الزر الأيمن يفتح **WIRED Console** والزر الأوسط يفتح **Wired Ambient**.
- **CRT Overlay**: طبقة scanlines + vignette على كل الشاشات (`LainCrt.qml`)، تتفعل/تتقفل لايف.
- **أصوات NAVI**:
  - `present-day.wav` في شاشة البداية: صوت أصلي 4.32 ثانية مولّد محليًا بـ Piper TTS (`present day` ثم `present time`) بدون أي مقطع من الأنمي، متزامن مع نص الـ splash (ظهور `present time` عند 0.63 من الزمن)، مع انتظار حتى 2 ثانية لحد ما PipeWire يجهّز الـ default sink، وبعدها صوت اسم الـ Layer.
  - 19 voice cue مولّدين محليًا بـ Piper TTS (`layer-01..13`, `os-ready`, `process-start`, `process-ready`, `lock`, `unlock`, `layer-changed`).
  - SFX الأساسية بجودة 48 kHz stereo (`click`, `notify`, `denied`, `startup`, `welcome`)، وكل Layer له نسخة مختلفة فعلًا من `click.wav` و`notify.wav` (تغيير pitch/نبرة لكل Layer، مش نسخ متطابقة) مع ربط تلقائي لأصوات النظام. **ملاحظة:** بعض أصوات Serpantinum الورادة من الأصل (17 ملف في `sounds/` خارج `sounds/lain/`) لسه بمعدلاتها الأصلية 44.1/22.05/11.025 kHz ومش جزء من SFX lain.
  - `lain-voice say "أي كلام"` للنطق الفوري (Piper TTS محلي).
- **NAVI WIRED CONSOLE**: `lain-wired` (أو `Super+Alt+G`) يفتح واجهة NAVI-07X بخمسة تبويبات (WIRED / MAIL / SCOPE / ARCHIVE / CMD)، و`lain-wired --ambient` (أو `Super+Alt+Shift+G`) يشغّل Wired Ambient screensaver متعدد الشاشات.
- **DEAD LETTER OFFICE**: `lain-letters` (أو `Super+Alt+Shift+E`) — سلسلة حكايات من 28 رسالة/نعي/محضر غير قابلة للتسليم، رسالة واحدة كل ليلة، مع ملاحظات NAVI على الهامش و`manual` (Field Manual Copy 3). نص صامت افتراضيًا، `--voice` اختياري، مفيش timer ولا نت ولا قراءة لملفاتك؛ الحالة في `~/.local/state/lainymedo/story/`. الأفكار الكاملة في [`docs/ideas.md`](docs/ideas.md).
- **Silence switch**: `lain-off` (أو `Super+Alt+Shift+L`) — أمر واحد يقفل صوت NAVI وSFX والإشعارات وCRT ويوقف الموسيقى وتدوير الخلفيات ويقفل نوافذ Lain المفتوحة؛ `lain-on` يرجعهم زي ما كانوا. بيحترمه `lain-theme switch` كمان، فتبديل الـ Layer مش هيرجّع الصوت بالغلط.
- **قفل Copland OS**: شاشة قفل سريعة ثابتة (بدون تأخير grim) بـ Backdrop/Clock/Dashboard/PowerControls، مع `lain-lock` كغلاف موثوق (`Super+L` / `Super+Alt+X` / زر الطاقة) وfallback لـ swaylock بألوان الـ Layer لو Quickshell وقع.
- **منتقي Layers**: `Super+Alt+T` — نافذة stacked بأسلوب أنمي، تنقل بالكيبورد و`Esc` للإغلاق، مع معاينة الخلفية والألوان.
- **خلفيات**: خلفيتان لكل Layer + **27 خلفية HQ** إضافية (مقاسين لكل واحدة) في حزمة `hq/` (آخر 5 قطع من Fauux وLainOS)، مع تدوير تلقائي كل 15 دقيقة وأوامر `next/prev/set` (الافتراضي حزمة HQ فقط، و`--all` يضيف خلفيات الـ Layer).
- **SDDM + GRUB**: لكل Layer قالب SDDM مستقل (Copland OS v1.3.0) في `layer-NN/sddm-Main.qml`؛ `lain-sddm-install` بينسخه لمجلد خاص `/usr/share/sddm/themes/lainymedo/` مع خطوط وخلفية و`scanlines.png` خاصة (metadata 2.0 / Qt 6، من غير لمس ثيم `ii-pixel`) ويدعم `--dry-run`/`--uninstall`. وثيم GRUB مجهز في `grub/lainymedo` مع `lain-grub-install` (backup + `--uninstall`).
- **تخصيص التطبيقات لكل Layer**: Brave (extension manifest)، GTK 3/4، Qt5/Qt6، btop، Zathura، Rofi، Mako، Dunst، Yazi، Lazygit، Starship، Alacritty، Kitty، Foot، Vesktop/Vencord (QuickCSS)، Obsidian (snippet)، Fastfetch، fish، وكلها بخطوط **Departure Mono / Pixelify Sans / Silkscreen**.
- **أوامر صيانة**: `lain-doctor` (فحص شامل يشمل سلامة الـ assets، صحة `present-day.wav` بالطاقة الصوتية، جودة 48 kHz لملفات lain، تميّز أصوات الـ Layers، وجود الـ QMLs والسكربتات)، `lain-theme crt|voice|status|doctor`، `LAIN_THEME_QUIET=1` للاختبار بدون صوت.
- **صوت اختياري للقفل**: `lock` / `unlock` cue مربوطين جوه `Lock.qml`.

---

## الـ 13 Layer

| # | Layer | Quote |
|---|-------|-------|
| 01 | WEIRD | I GOT AN E-MAIL |
| 02 | GIRLS | WHO IS THE USER? |
| 03 | PSYCHE | I'M NOT LAIN |
| 04 | RELIGION | GOD IS IN THE WIRED |
| 05 | DISTORTION | THIS ISN'T REAL |
| 06 | KIDS | I'LL ALWAYS BE HERE |
| 07 | SOCIETY | NO MATTER WHERE YOU GO, EVERYONE'S CONNECTED |
| 08 | RUMORS | RUMORS SPREAD IN THE WIRED |
| 09 | PROTOCOL | PROTOCOL |
| 10 | LOVE | I LOVE YOU, LAIN |
| 11 | INFORNOGRAPHY | THE WIRED IS EVERYWHERE |
| 12 | LANDSCAPE | EVERYTHING IS CONNECTED |
| 13 | EGO | I AM LAIN |

الجدول الكامل (Quote 2 + ألوان الـ palette): [`docs/layers.md`](docs/layers.md)

---

## الاختصارات

Niri محافظ على عضلات Hyprland (`Super = Mod`) مع إضافات Lain:

| الاختصار | الوظيفة |
|----------|---------|
| `Super+Alt+T` | فتح منتقي الـ 13 Layer |
| `Super+Alt+M` | تشغيل/إيقاف موسيقى Lain الخلفية |
| `Super+Alt+N` | تشغيل SFX الإشعار |
| `Super+Alt+W` / `Super+Alt+Shift+W` | الخلفية التالية / السابقة |
| `Super+Alt+C` | تشغيل/إيقاف CRT scanline overlay |
| `Super+Alt+V` | نطق اسم الـ Layer الحالي بصوت NAVI |
| `Super+Alt+Shift+V` | كتم/تشغيل أصوات NAVI |
| `Super+Alt+Shift+T` | Layer عشوائي |
| `Super+Alt+G` / `Super+Alt+Shift+G` | Wired Console / Wired Ambient screensaver |
| `Super+Alt+Shift+E` | فتح مكتب الرسائل الميتة (`lain-letters`) في Kitty |
| `Super+Alt+Shift+L` | كتم كل حاجة (`lain-off`) — الرجوع بـ `lain-on` |
| `Super+Alt+P` | btop في Kitty (`kitty --class lain-console -e btop`) |
| `Super+Shift+N` | تشغيل `lain-doctor` |
| `Super+L` / `Super+Alt+X` / زر الطاقة | قفل الشاشة (`lain-lock` / instant lock) |
| `Super+Alt+Escape` | إعادة تشغيل Serpantinum |
| `Super+Ctrl+Alt+C` | إعادة تحميل إعدادات Niri |
| `Alt+Tab` / `Alt+Shift+Tab` | Recent-windows switcher (معاينات) |
| `Super+Alt+L` | Night light toggle |
| `Super+Alt+B` | BitChord toggle |
| `Super+D` | Launcher |
| `Super+H` | Guide / Settings |
| `Super+E` | الملفات (Nautilus) |
| `Super+Return` | Kitty |
| `Super+F` | Firefox |
| `Super+W` | Wallpaper panel |
| `Super+M` | Music panel |
| `Super+B` | System panel |
| `Super+S` | Calendar |
| `Super+N` | Network |
| `Super+V` | Volume |
| `Super+R` | إعادة تحميل Serpantinum |
| `Super+Alt+Space` | تبديل لغة الكيبورد |
| `Super+Shift+R` / `Super+Ctrl+R` | تدوير عرض الأعمدة |

> بعض اختصارات Niri الأصلية (مثل `Mod+Alt+H/J/K/L` للتنقل). أوامر شخصية زي `hypr-ocr` / `hypr-screen-record` / `study-mode` مربوطة في `config/niri/config.kdl` كأدوات اختيارية غير مرفوعة مع الريبو (no-op لو مش متثبتة). `Mod+Alt+B` بيشتغل فقط لو `bitchord-desktop-revived` متثبت.

---

## الأوامر

| الأمر | الوظيفة |
|-------|---------|
| `lain-theme status` | حالة الـ Layer الحالي، الألوان، الخلفية، الموسيقى، CRT/Voice |
| `lain-theme list` | قائمة الـ 13 Layer |
| `lain-theme switch layer-NN` | تبديل كامل: Niri + التطبيقات + الأدوات + الإشعار + الصوت (مايلمسش SDDM) |
| `lain-theme next` / `prev` / `random` | تبديل سريع |
| `lain-theme crt [on\|off\|toggle]` | تشغيل/إيقاف CRT overlay |
| `lain-theme voice [on\|off\|toggle]` | كتم/تشغيل أصوات NAVI |
| `lain-theme doctor` | فحص شامل (نفس `lain-doctor`) |
| `lain-theme picker` | فتح منتقي الـ Layers |
| `lain-voice list` | قائمة الأصوات المتاحة |
| `lain-voice layer` / `random` | نطق Layer الحالي / عشوائي |
| `lain-voice say "text"` | نطق أي جملة بصوت NAVI (Piper TTS) |
| `lain-voice lock` / `unlock` | أصوات القفل/الفتح |
| `lain-doctor` | فحص شامل: الحالة، Niri، الـ shell، سلامة الـ assets، الخطوط، الأصوات، الخلفيات، التطبيقات، SDDM، GRUB، الإصدار |
| `lain-splash` | تشغيل شاشة البداية مع الصوت المتزامن (ينتظر PipeWire ثم `present-day.wav` ثم صوت الـ Layer) |
| `lain-layers` | تشغيل منتقي الـ Layers مباشرةً |
| `lain-wired [--ambient]` | فتح NAVI Wired Console أو Wired Ambient screensaver |
| `lain-letters [next\|N\|list\|status\|manual]` | مكتب الرسائل الميتة: رسالة جديدة كل ليلة، أو إعادة قراءة، أو الدليل |
| `lain-letters --voice` | قراءة الرسالة التالية بصوت NAVI (لو الصوت مش مقفول بـ `lain-off`) |
| `lain-off` / `lain-on` / `lain-off --status` | سكوت كامل لكل طبقات Lain / الرجوع / الحالة |
| `lain-letters reply` | دفتر الردود: سؤال اختياري بعد كل 4 رسايل؛ سطر واحد أو تركه فاضي |
| `lain-letters manual --blank` / `lain-blank-pages` | الصفحات الفاضية من الدليل، صفحة كل أسبوع |
| `lain-lexicon` · `lain-errors` · `lain-second-desk` · `lain-house-rules` | حكايات يومية قصيرة: قاموس NAVI، كتاب الأخطاء، المكتب التاني، قواعد البيت |
| `lain-unread` · `lain-repair-manual` · `lain-guestbook` · `lain-late-reply` | اللي اتقراش · دليل الإصلاح (20 خطوة) · دفتر الزوار · الرد المتأخر |
| `lain-unplugged` · `lain-field-guide` · `lain-checklist` · `lain-quiet-hours` | اللي فصلوا · دليل الحشرات الآلية · قائمة الحارس · مقالات الانتظار |
| `lain-switchboard` | لوحة التوصيل: مكالمة كل ليلة، ترد أو تسيبها ترن |
| `lain-wrong-number [3 digits]` | تليفون قديم من غير خط خارجي: 10 أرقام |
| `lain-copies [copy\|N\|reset]` | قصيدة بتتنسخ 15 مرة، كل نسخة بتفقد شوية |
| `lain-annex` | طرفية 1998 بشجرة ملفات خيالية (أوامر محدودة، مفيش shell حقيقي) |
| `lain-ghostwriter [--name NAME]` | NAVI يكتب رسالة بالنيابة عنك (9 رسايل متكتبة؛ اسم مستعار اختياري) |
| `lain-copybook` | الدفتر المستعار: NAVI بينسخ سطر شعر عربي، صفحة كل أسبوع |
| `lain-night-watch [tick\|tail N]` | دفتر ليل المكتب: سطر صامت الساعة 03:17 لو الجهاز صاحي (timer؛ `lain-off` بيوقفه) |
| `lain-deadline [N\|list\|status]` | صوت على الخط الميت: 8 رسايل صوتية محلية، صوت بس (Ctrl+C يوقف؛ `lain-off` بيسكّته) |
| `lain-margins` · `lain-packing` · `lain-sounds` | هوامش دليل المكتب · جرد درج الموظفة القديمة · كتالوج الأصوات الصغيرة (10 ليالي لكل واحدة) |
| `lain-lock [--static\|--reauth\|--freeze]` | قفل الشاشة عبر Serpantinum مع fallback لـ swaylock |
| `lain-wallpaper-rotate [--all] [list\|next\|prev\|set N\|hq-NN]` | تدوير/اختيار خلفيات HQ (أو الكل مع `--all`) |
| `lain-sfx [name]` | تشغيل SFX من مكتبة Lain |
| `lain-music [start\|stop\|toggle\|status]` | التحكم في خدمة الموسيقى الخلفية |
| `lain-welcome` | لوحة ترحيب NAVI في الطرفية |
| `lainymedo [status\|validate\|version]` | هوية/تشغيل Niri |
| `lain-grub-install [--dry-run\|--uninstall]` | تثبيت/إزالة ثيم GRUB بأمان (backup، يحتاج sudo) |
| `lain-sddm-install [--layer layer-NN\|--dry-run\|--uninstall]` | تثبيت/إزالة ثيم SDDM في مجلد مستقل (يحتاج sudo) |
| `lain-voice-tts-install` | تثبيت Piper TTS + موديل amy لـ `lain-voice say` |
| `lain-themes-build.py` | إعادة بناء كل الـ Layer suites من المصادر (سكربت Python تنفيذي في `~/.local/bin`؛ لو مش في الـ PATH: `python3 ~/.local/bin/lain-themes-build.py`) |
| `lain-theme-apps.py <layer>` | إعادة توليد ثيمات التطبيقات فقط (`python3 ~/.local/bin/lain-theme-apps.py layer-07`) |
| `lain-wallpaper-pack.py` | توليد حزمة خلفيات إضافية (`python3 ~/.local/bin/lain-wallpaper-pack.py`) |
| `lain-layer-tag` | طباعة/وسم رقم الـ Layer الحالي |
| `lain-bitchord-theme` | توليد ثيم BitChord من ألوان الـ Layer الحالي |
| `lain_story.py` | مكتبة مشتركة لحكايات Annex 7 (تُستدعى من السكربتات، مش أمر يومي) |
| `lain-tui.sh` | دوال TUI المشتركة للمثبّت (تُحمَّل بـ `source`، مش أمر مستقل) |

مثال تبديل صامت للاختبار:

```bash
LAIN_THEME_QUIET=1 lain-theme switch layer-07
```

---

## التركيب

### المتطلبات

- **Niri 26.04+** على Wayland.
- **Serpantinum (Quickshell)** مثبت في `~/.local/share/serpantinum` (الريبو ده overlay + الشِل المعدّل فوقه؛ ملفات الـ assets الأساسية الكبيرة زي باقي الخطوط والأصوات مش معادة هنا).
- حزم أساسية: `python3`, `jq`, `ffmpeg` (preflight إلزامي)، بالإضافة إلى `quickshell`, `niri`, `pipewire`, `python-pillow`, `python-yaml`, `grim`, `wtype`, `notify-send` (libnotify)، `fc-cache` (fontconfig), `matugen`, `mpv`, `playerctl`, `wl-clipboard`, `cliphist`, `imagemagick`, `socat`, `rofi`, `curl`.
- تطبيقات (اختيارية لكن الثيمات متجهزة لها): `kitty`, `foot`, `alacritty`, `rofi`, `mako`, `btop`, `starship`, `yazi`, `lazygit`, `zathura`, `fastfetch`, `mpv`.
- اختياري: SDDM (يُثبّت ثيمه في مجلد `lainymedo` خاص)، GRUB، Brave، Obsidian، Vesktop، BitChord Desktop، و`swaylock` كـ fallback لقفل الشاشة. سكربتات `distro/` و`install-deps.sh` بتثبت الحزم حسب التوزيعة.

### خطوات التثبيت

```bash
git clone --depth 1 https://github.com/khedrwalady2468/lainymedo.git
cd lainymedo
./install.sh --dry-run        # معاينة الأول (أعداد الملفات اللي هتتغير)
./install-deps.sh             # (اختياري) تثبيت حزم التوزيعة + التثبيت
./install.sh --with-tts       # تثبيت + Piper TTS (اختياري)
```

`install.sh` بيعمل:
1. preflight للحزم الأساسية قبل لمس `$HOME` (مع `--force` للتجاوز و`--deps` لتثبيت الحزم).
2. نسخ احتياطي لأي ملف متعارض إلى `~/.lainymedo-backup-<timestamp>/` وتسجيل كل ملف/مجلد أضافه في `~/.local/state/lainymedo/`.
3. نسخ `share/lain-themes` → `~/.local/share/lain-themes`، و`share/serpantinum` → `~/.local/share/serpantinum`، والخطوط → `~/.local/share/fonts/lain`، وملف الجلسة.
4. نسخ الـ scripts → `~/.local/bin` وعمل symlinks لـ `serpantinum` / `serpantinumd`.
5. نسخ `config/*` → `~/.config/*` و `~/.dmrc` (`Session=niri`) حسب الاختيار؛ على TTY بيسأل قبل تعارض أي config (`--configs=ask|all|none`، `--only=...`، `--skip-configs=...`).
6. إعادة كتابة أي مسار `/home/devilman` للمسار الحالي `$HOME`، `niri validate` قبل/بعد، و`fc-cache`.
7. خدمات `lain-wallpaper-rotate.timer` و`lain-ambient.service` **مقفولة افتراضيًا** — فعّلها بـ `--with-wallpaper-rotation` / `--with-ambient`.

خيارات: `--dry-run`، `--only=share,scripts,config`، `--configs=ask|all|none`، `--skip-configs=list`، `--yes`، `--force`، `--deps`، `--no-services`، `--with-tts`، `--with-ambient`، `--with-wallpaper-rotation`، `--uninstall`، `--purge` (مع `--uninstall`)، وخيارات TUI `--plain`/`--mute`/`--kitty`.

إلغاء التثبيت: `./install.sh --uninstall` (يرجع الملفات من الباك أب ويشيل اللي اتضاف). بيوقف كمان `lain-wallpaper-rotate.timer` و`lain-ambient.service` و`lain-night-watch.timer`. للسلامة، بيسيب الحالة والنسخ الاحتياطية: `~/.local/state/lainymedo/` (الحكاية، الإعدادات، backups بتاعة التطبيقات/SDDM) و`~/.lainymedo-backup-*/`. لو عايز تنظيف كامل بعد الإلغاء: `./install.sh --uninstall --purge` — بيحذف كمان `~/.local/state/lainymedo/`، وملفات `lain-*` من `~/.local/state/serpantinum/` (`lain-layer`, `lain-splash.json`, `lain-greeting`, `lain-wallpaper-index.txt`)، وكل `~/.lainymedo-backup-*/`. **مش** بيحذف `~/.local/share/lain-voice/` (موديل Piper) ولا ملفاتك/موسيقاك. تفاصيل إضافية في [`docs/install.md`](docs/install.md).

### خطوات يدوية بعد التثبيت

1. **تسجيل الخروج** واختيار جلسة **Niri / Lainymedo** من شاشة الدخول.
2. **ثيم SDDM** (يحتاج sudo — مجلد خاص `/usr/share/sddm/themes/lainymedo/`، مش بيلمس `ii-pixel`):
   ```bash
   lain-sddm-install --dry-run
   lain-sddm-install --layer layer-12
   # إزالة: lain-sddm-install --uninstall
   ```
   بعد تبديل الـ Layer شغّل `lain-sddm-install` تاني لتحديث شاشة الدخول.
3. **ثيم GRUB** (يحتاج sudo، مع backup و`--dry-run`/`--uninstall`):
   ```bash
   lain-grub-install --dry-run
   lain-grub-install
   ```
4. **ثيم Brave**: افتح `brave://extensions` → Developer mode → **Load unpacked** → `~/.local/share/lain-themes/brave-theme-current`.
5. **Obsidian** (اختياري/opt-in): `lain-theme switch layer-NN --with-obsidian` (بيعمل backup لـ `appearance.json` ويضيف snippet من غير ما يمسح إعداداتك).
6. **الموسيقى الخلفية**: ضع الملفات دي في `~/.local/share/music/lain/` (مش مرفوعة للريبو بسبب حقوق النشر — القائمة في [`docs/music-tracks.txt`](docs/music-tracks.txt)):
   - `01. lain's Theme.mp3`
   - `04. Mist of a Different Dimension.mp3`
   - `12. lain's Theme (Reprise).mp3`
   - `lain-wired-loop.wav` (اختياري — الخدمة تفضّل ملفات mp3/flac/ogg/m4a/opus الكاملة وتستخدم wav كـ fallback)
7. **Piper TTS** (لو مشيت `--with-tts`): `lain-voice-tts-install` (بيعمل venv في `~/.local/share/lain-voice/venv`، يثبّت `piper-tts==1.9.3` من PyPI وموديل `en_US-amy-medium` من HuggingFace).
8. **الفحص**:
   ```bash
   lain-doctor
   niri validate -c ~/.config/niri/config.kdl
   ```

---

## هيكل الريبو

```text
lainymedo/
├── install.sh / install-deps.sh # مثبت آمن (backup/dry-run/uninstall) + تثبيت الحزم
├── distro/                     # سكربتات Arch/Debian/Fedora/openSUSE/Void/Alpine/Gentoo/NixOS
├── README.md / README.en.md
├── LICENSE + LICENSE-MIT + LICENSE-AGPL-3.0
├── CREDITS.md / ASSETS.md
├── screenshots/                # لقطات من الديسكتوب الفعلي
├── docs/
│   ├── layers.md               # جدول الـ 13 Layer والألوان
│   ├── install.md              # دليل التثبيت/الإزالة/الترخيص
│   └── music-tracks.txt        # أسماء ملفات الموسيقى المتوقعة
├── scripts/                    # كل أوامر lain-* + lainymedo
├── config/
│   ├── niri/config.kdl         # Niri + lainymedo identity + binds
│   ├── kitty/ foot/ alacritty/ rofi/ mako/ dunst/ btop/ yazi/ lazygit/ zathura/
│   ├── fish/                   # config.fish + conf.d/lain-{colors,effects}.fish
│   ├── gtk-3.0/ gtk-4.0/ qt5ct/ qt6ct/
│   ├── vesktop/settings/quickCss.css
│   ├── fastfetch/ obsidian/ serpantinum/settings.json
│   ├── systemd/user/           # lain-ambient + lain-wallpaper-rotate
│   ├── environment.d/
│   └── dmrc
└── share/
    ├── fonts/lain/             # Departure Mono, Pixelify Sans, Silkscreen, ...
    ├── wayland-sessions/lainymedo.desktop
    ├── lain-themes/
    │   ├── layer-01 … layer-13 # theme.json, wallpapers, sddm-Main.qml, apps/
    │   ├── hq/                 # 27 خلفية HQ × مقاسين
    │   ├── grub/lainymedo/     # ثيم GRUB مجهز
    │   ├── brave-theme-current/
    │   ├── LayerPicker.qml / PresentDaySplash.qml / NaviWired.qml / WiredAmbient.qml / layers.json
    │   └── README.md
    └── serpantinum/            # overlay الشِل المعدّل
        ├── bin/                # serpantinum / serpantinumd
        └── src/
            ├── quickshell/     # شِل Serpantinum معدّل (AGPL-3.0)
            ├── scripts/        # qs_manager.sh ... إلخ
            └── assets/         # shaders, fonts, widgets, matugen, themes, sounds, languages
```

---

## ملاحظات

- **الخطوط**: الخط الأساسي للـ UI والطرفية **Departure Mono**، العناوين **Pixelify Sans Bold**، الليبلز **Silkscreen** (والخطوط القديمة `VT323` / `Share Tech Mono` موجودة كـ fallback فقط).
- **الـ CRT**: بيتحكم فيه `lainTheme.crt` في `~/.config/serpantinum/settings.json` (أو `lain-theme crt toggle`).
- **الأصوات**: `lainTheme.voice` (أو `lain-theme voice toggle`)؛ كل الأصوات بتشتغل بـ `pw-play` (SFX الأساسية 48 kHz stereo، والـ splash ينتظر جاهزية الـ sink). تفاصيل الحقوق في `ASSETS.md`.
- **القفل**: `Lock.qml` بيشغل `lain-voice lock` / `unlock`؛ شاشة القفل معاد تصميمها سريعة وثابتة، و`lain-lock` بيستخدم Serpantinum IPC ويرجع لـ swaylock بألوان الـ Layer لو الـ shell مش شغال. جرب القفل على شاشتك قبل الاعتماد عليه.
- **الموسيقى المحيطة**: `lain-ambient-start` يشغّل أولاً ملفات OST الكاملة (mp3/flac/ogg/m4a/opus) من `~/.local/share/music/lain/`، ويرجع لملفات wav فقط لو مفيش غيرها.
- **SDDM/GRUB**: الكتابة في `/usr/share` و`/boot` محتاجة sudo، عشان كده `install.sh` مش بيلمسهم؛ استخدم `lain-sddm-install` و`lain-grub-install` (بيدعموا `--dry-run` و`--uninstall`).
- **الملفات غير المرفوعة**: الموسيقى (حقوق نشر)، Piper runtime/model (يتنزّلوا بـ `lain-voice-tts-install` في venv)، backups، ملفاتك الشخصية الأخرى.
- **شِل Serpantinum**: `share/serpantinum/` نسخة معدّلة كاملة مع الـ assets تحت AGPL-3.0-or-later (upstream commit `1fc3d845`، version `2.8.3-lainymedo.1`، `package-managed` marker عشان الـ updater مايقترحش تحديثات incompatible).

---

## الحقوق

المشروع fan-made وغير تجاري. حقوق **Serial Experiments Lain** ملك أصحابها، والخلفيات/الرسومات من مجتمع LainOS/Fauux/OmniDisplay ومش تحت MIT، والخطوط تحت ترخيص OFL. الكود والسكربتات والإعدادات الأصلية تحت MIT، وشِل Serpantinum المعدّل تحت AGPL-3.0-or-later. التفاصيل الكاملة في [`LICENSE`](LICENSE)، [`CREDITS.md`](CREDITS.md)، و[`ASSETS.md`](ASSETS.md).
