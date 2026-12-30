# lainymedo

> **Serial Experiments Lain × Niri + Serpantinum**
> *Present day, present time.*

ديسكتوب Wayland كامل بطابع **Serial Experiments Lain**: واجهة **Niri 26.04** مع شِل **Serpantinum (Quickshell)**، و**13 Layer** (لِير لكل حلقة) كل واحد فيهم بـ palette وخطوط وخلفيات وثيم SDDM وquote للقفل وموسيقى وSFX وثيمات تطبيقات مستقلة، مع طبقة CRT، أصوات NAVI، شاشة بداية (Splash)، منتقي Layers، وتخصيص كامل للتطبيقات والطرفيات.

<p align="center">
  <img src="screenshots/desktop.png" alt="lainymedo desktop — Layer:12 LANDSCAPE" width="900">
</p>

<table>
  <tr>
    <td width="50%"><img src="screenshots/lain-guide.png" alt="LAIN OS settings tab"></td>
    <td width="50%"><img src="screenshots/layer-picker.png" alt="13 Layer picker"></td>
  </tr>
  <tr>
    <td align="center"><sub>تبويب LAIN OS في Settings</sub></td>
    <td align="center"><sub>منتقي الـ 13 Layer</sub></td>
  </tr>
</table>

<p align="center">
  <img src="screenshots/splash.png" alt="Present Day splash" width="700">
  <br><sub>شاشة البداية مع صوت <code>present day, present time</code> ثم صوت الـ Layer</sub>
</p>

---

## المميزات

- **13 LAYER suite** كاملة: كل Layer فيه palette خاصة (أزرق/سماوي عتيق مع كريمي ووردي)، خطوط Pixel، خلفيات بمقاسين 1920×1080 و1600×900، ثيم SDDM خاص، quote للقفل، SFX، موسيقى خلفية، وثيمات تطبيقات.
- **هوية laynymedo**: wrapper للنيري (`lainymedo`) + ملف جلسة Wayland + متغيرات `LAIN_DESKTOP` / `LAIN_SHELL` / `LAIN_THEME_DIR` + رأس config مخصص، مع إبقاء `.dmrc` على `Session=niri` لضمان جلسة تعمل دائمًا.
- **واجهة Serpantinum بطابع Lain**: TopBar / SideBar / Launcher / Dock / OSD / System Panel / Notifications / Lock Screen / Guide Popup مضاف لهم حدود وrails وcorner ticks وألوان الـ Layer الحالية، وتبويب **LAIN OS** جديد في Settings فيه الـ 13 Layer + تبديل CRT/Voice + تشخيصات.
- **Lain Face** في البار: شارة `L//NN` للـ Layer الحالي، عرض متجاوب (تخفي العمود الفرعي لو الشاشة ضيقة)، والضغط عليها يفتح إعدادات Lain.
- **CRT Overlay**: طبقة scanlines + vignette على كل الشاشات (`LainCrt.qml`)، تتفعل/تتقفل لايف.
- **أصوات NAVI**:
  - `present-day.wav` في شاشة البداية + صوت اسم الـ Layer بعد الـ splash.
  - 19 voice cue مولّدين محليًا بـ Piper TTS (`layer-01..13`, `os-ready`, `process-start`, `process-ready`, `lock`, `unlock`, `layer-changed`).
  - SFX خاصة لكل Layer (click / notify) وربط تلقائي لأصوات النظام.
  - `lain-voice say "أي كلام"` للنطق الفوري (Piper TTS محلي).
- **منتقي Layers**: `Super+Alt+T` — نافذة stacked بأسلوب أنمي، تنقل بالكيبورد و`Esc` للإغلاق، مع معاينة الخلفية والألوان.
- **خلفيات**: خلفيتان لكل Layer + **22 خلفية HQ** إضافية (مقاسين لكل واحدة) في حزمة `hq/`، مع تدوير تلقائي كل 15 دقيقة وأوامر `next/prev/set`.
- **SDDM + GRUB**: ثيم SDDM جاهز لكل Layer (يتحدث مع `lain-theme switch`)، وثيم GRUB مجهز في `grub/lainymedo` مع سكربت تثبيت.
- **تخصيص التطبيقات لكل Layer**: Brave (extension manifest)، GTK 3/4، Qt5/Qt6، btop، Zathura، Rofi، Mako، Dunst، Yazi، Lazygit، Starship، Alacritty، Kitty، Foot، Vesktop/Vencord (QuickCSS)، Obsidian (snippet)، Fastfetch، fish، وكلها بخطوط **Departure Mono / Pixelify Sans / Silkscreen**.
- **أوامر صيانة**: `lain-doctor` (فحص 66+ حاجة)، `lain-theme crt|voice|status|doctor`، `LAIN_THEME_QUIET=1` للاختبار بدون صوت.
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

> بعض اختصارات Niri الأصلية (مثل `Mod+Alt+H/J/K/L` للتنقل) وأي أوامر شخصية زي `hypr-ocr` / `hypr-screen-record` / `study-mode` / `bitchord-desktop-revived` موجودة في `config/niri/config.kdl` لكنها مش جزء من هذا الريبو — عدّلها أو شيلها حسب جهازك.

---

## الأوامر

| الأمر | الوظيفة |
|-------|---------|
| `lain-theme status` | حالة الـ Layer الحالي، الألوان، الخلفية، الموسيقى، CRT/Voice |
| `lain-theme list` | قائمة الـ 13 Layer |
| `lain-theme switch layer-NN` | تبديل كامل: Niri + SDDM + التطبيقات + الأدوات + الإشعار + الصوت |
| `lain-theme next` / `prev` / `random` | تبديل سريع |
| `lain-theme crt [on\|off\|toggle]` | تشغيل/إيقاف CRT overlay |
| `lain-theme voice [on\|off\|toggle]` | كتم/تشغيل أصوات NAVI |
| `lain-theme doctor` | فحص شامل (نفس `lain-doctor`) |
| `lain-theme picker` | فتح منتقي الـ Layers |
| `lain-voice list` | قائمة الأصوات المتاحة |
| `lain-voice layer` / `random` | نطق Layer الحالي / عشوائي |
| `lain-voice say "text"` | نطق أي جملة بصوت NAVI (Piper TTS) |
| `lain-voice lock` / `unlock` | أصوات القفل/الفتح |
| `lain-doctor` | فحص 66+ نقطة: الحالة، Niri، الـ shell، الخطوط، الأصوات، الخلفيات، التطبيقات، SDDM، GRUB |
| `lain-splash` | تشغيل شاشة البداية مع الصوت المتزامن |
| `lain-layers` | تشغيل منتقي الـ Layers مباشرةً |
| `lain-wallpaper-rotate [list\|next\|prev\|set N]` | تدوير/اختيار الخلفيات (Layer + HQ) |
| `lain-sfx [name]` | تشغيل SFX من مكتبة Lain |
| `lain-music [start\|stop\|toggle\|status]` | التحكم في خدمة الموسيقى الخلفية |
| `lain-welcome` | لوحة ترحيب NAVI في الطرفية |
| `lainymedo [status\|validate\|version]` | هوية/تشغيل Niri |
| `lain-grub-install` | تثبيت ثيم GRUB (يحتاج sudo) |
| `lain-voice-tts-install` | تثبيت Piper TTS + موديل amy لـ `lain-voice say` |
| `lain-themes-build.py` | إعادة بناء كل الـ Layer suites من المصادر |
| `lain-theme-apps.py <layer>` | إعادة توليد ثيمات التطبيقات فقط |
| `lain-wallpaper-pack.py` | توليد حزمة خلفيات إضافية |

مثال تبديل صامت للاختبار:

```bash
LAIN_THEME_QUIET=1 lain-theme switch layer-07
```

---

## التركيب

### المتطلبات

- **Niri 26.04+** على Wayland.
- **Serpantinum (Quickshell)** مثبت في `~/.local/share/serpantinum` (الريبو ده overlay + الشِل المعدّل فوقه؛ ملفات الـ assets الأساسية الكبيرة زي باقي الخطوط والأصوات مش معادة هنا).
- حزم أساسية: `quickshell`, `pipewire`, `ffmpeg`, `jq`, `python3`, `python-pillow`, `python-yaml`, `grim`, `wtype`, `notify-send` (libnotify)، `fc-cache` (fontconfig).
- تطبيقات (اختيارية لكن الثيمات متجهزة لها): `kitty`, `foot`, `alacritty`, `rofi`, `mako`, `btop`, `starship`, `yazi`, `lazygit`, `zathura`, `fastfetch`, `mpv`.
- اختياري: SDDM بثيم `ii-pixel`، GRUB، Brave، Obsidian، Vesktop، Clipse.

### خطوات التثبيت

```bash
git clone https://github.com/khedrwalady2468/lainymedo.git
cd lainymedo
./install.sh --dry-run        # معاينة الأول
./install.sh --with-tts       # تثبيت + Piper TTS (اختياري)
```

`install.sh` بيعمل:
1. نسخ احتياطي لأي ملف موجود إلى `~/.lainymedo-backup-<timestamp>/`.
2. نسخ `share/lain-themes` → `~/.local/share/lain-themes`، و`share/serpantinum` فوق `~/.local/share/serpantinum`، والخطوط → `~/.local/share/fonts/lain`، وملف الجلسة.
3. نسخ الـ scripts → `~/.local/bin` وعمل symlinks لـ `serpantinum` / `serpantinumd`.
4. نسخ `config/*` → `~/.config/*` و `~/.dmrc` (`Session=niri`).
5. إعادة كتابة أي مسار `/home/devilman` للمسار الحالي `$HOME`، ثم `fc-cache` وتفعيل `lain-wallpaper-rotate.timer` و`lain-ambient.service`.

خيارات: `--dry-run`، `--no-services`، `--with-tts`.

### خطوات يدوية بعد التثبيت

1. **تسجيل الخروج** واختيار جلسة **Niri / Lainymedo** من شاشة الدخول.
2. **ثيم SDDM** (يحتاج sudo):
   ```bash
   sudo cp ~/.local/share/lain-themes/layer-12/sddm-Main.qml \
     /usr/share/sddm/themes/ii-pixel/Main.qml
   ```
   بعدها كل `lain-theme switch` بيحدّث النسخة المثبتة تلقائيًا (لو عندك صلاحية كتابة عليها).
3. **ثيم GRUB** (يحتاج sudo):
   ```bash
   lain-grub-install
   ```
4. **ثيم Brave**: افتح `brave://extensions` → Developer mode → **Load unpacked** → `~/.local/share/lain-themes/brave-theme-current`.
5. **Obsidian**: انسخ `~/.config/obsidian/lain-theme.css` إلى `<vault>/.obsidian/snippets/lain-theme.css` وفعّله من Appearance.
6. **الموسيقى الخلفية**: ضع الملفات دي في `~/.local/share/music/lain/` (مش مرفوعة للريبو بسبب حقوق النشر — القائمة في [`docs/music-tracks.txt`](docs/music-tracks.txt)):
   - `01. lain's Theme.mp3`
   - `04. Mist of a Different Dimension.mp3`
   - `12. lain's Theme (Reprise).mp3`
   - `lain-wired-loop.wav`
7. **Piper TTS** (لو مشيت `--with-tts`): `lain-voice-tts-install` (بينزّل `piper-tts` من PyPI وموديل `en_US-amy-medium` من HuggingFace إلى `~/.local/share/lain-voice`).
8. **الفحص**:
   ```bash
   lain-doctor
   niri validate -c ~/.config/niri/config.kdl
   ```

---

## هيكل الريبو

```text
lainymedo/
├── install.sh                  # مثبت آمن مع backup + dry-run
├── README.md / README.en.md
├── LICENSE / CREDITS.md
├── screenshots/                # لقطات من الديسكتوب الفعلي
├── docs/
│   ├── layers.md               # جدول الـ 13 Layer والألوان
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
    │   ├── hq/                 # 22 خلفية HQ × مقاسين
    │   ├── grub/lainymedo/     # ثيم GRUB مجهز
    │   ├── anime-stills/ ref/  # مصادر إعادة البناء
    │   ├── brave-theme-current/
    │   ├── LayerPicker.qml / PresentDaySplash.qml / layers.json
    │   └── README.md
    └── serpantinum/            # overlay الشِل المعدّل
        ├── bin/                # serpantinum / serpantinumd
        └── src/
            ├── quickshell/     # الشِل كامل مع تعديلات Lain
            ├── scripts/        # qs_manager.sh ... إلخ
            └── assets/         # languages, themes/Lain*, lain/, sounds/lain/, fonts/
```

---

## ملاحظات

- **الخطوط**: الخط الأساسي للـ UI والطرفية **Departure Mono**، العناوين **Pixelify Sans Bold**، الليبلز **Silkscreen** (والخطوط القديمة `VT323` / `Share Tech Mono` موجودة كـ fallback فقط).
- **الـ CRT**: بيتحكم فيه `lainTheme.crt` في `~/.config/serpantinum/settings.json` (أو `lain-theme crt toggle`).
- **الأصوات**: `lainTheme.voice` (أو `lain-theme voice toggle`)؛ كل الأصوات بتشتغل بـ `pw-play`.
- **القفل**: `Lock.qml` بيشغل `lain-voice lock` / `unlock`؛ هيئة القفل نفسها متعدلة بخطوط وألوان Lain لكن جرب القفل على شاشتك قبل الاعتماد عليه.
- **SDDM/GRUB**: الكتابة في `/usr/share` و`/boot` محتاجة sudo، عشان كده `install.sh` مش بيلمسهم.
- **الملفات غير المرفوعة**: الموسيقى (حقوق نشر)، Piper runtime/model (يتنزّلوا بـ `lain-voice-tts-install`)، backups، ملفاتك الشخصية الأخرى.
- **المتطلبات غير المرفوعة**: تطبيق Serpantinum الأساسي (الريبو overlay فوقه) وبعض سكربتاتك الشخصية المذكورة في `config.kdl`.

---

## الحقوق

المشروع fan-made وغير تجاري. حقوق **Serial Experiments Lain** ملك أصحابها، والخلفيات/الرسومات من مجتمع LainOS/Fauux ومصادرها الأصلية، والخطوط تحت ترخيص OFL. تفاصيل كاملة في [`CREDITS.md`](CREDITS.md).
