# 🪟 تثبيت Flutter على ويندوز — خطوة بخطوة (PowerShell)

> سبب الخطأ عندك: الأمر `flutter` غير موجود في النظام. الحل: تنزيل Flutter وإضافته إلى PATH.

---

## الخطوة 0 — ملاحظة مهمة على المجلد الذي أنت فيه

أنت الآن في:

```
E:\projects\CliniTime\medigo-main
```

هذا **مجلد مشروع آخر (medigo)**، وليس التطبيق الذي بنيناه. تطبيق الرزنامة داخل مجلد اسمه `doctor-calendar`، وهو بدوره داخل مستودع `platform_smart_time`.

⚠️ **لا تشغّل `flutter run` داخل `medigo-main`** — قد تحاول الحزم والبناء على مشروع ليس لنا.

للتحقق من مكانك: `Get-ChildItem` ويجب أن ترى مجلداً اسمه `doctor-calendar` ومعه `pubspec.yaml` بداخله.

---

## الخطوة 1 — تنزيل Flutter (يدوياً — الأسهل على ويندوز)

1. افتح هذا الرابط في المتصفح:

```
https://storage.googleapis.com/flutter_infra_release/releases/stable/windows/flutter_windows_3.35.7-stable.zip
```

> الحجم ~1.64 GB. (نسخة 3.35.7 متوافقة تماماً مع تطبيقنا الذي يحتاج Dart ^3.9.2)

2. أنشئ مجلداً للتثبيت — مثال:

```
E:\dev\flutter
```

3. افتح ملف ZIP ← استخرجه داخل `E:\dev` بحيث تصبح النتيجة:

```
E:\dev\flutter\bin\flutter.bat
```

> لا تستخرج الملفات داخل `C:\Program Files` لأنها تحتاج صلاحيات مدير وقد تُشوّش على المطوّرين.

بديل عبر PowerShell (تنزيل + استخراج تلقائي):

```powershell
New-Item -ItemType Directory -Force E:\dev | Out-Null
$zip = "$env:TEMP\flutter.zip"
Invoke-WebRequest -Uri "https://storage.googleapis.com/flutter_infra_release/releases/stable/windows/flutter_windows_3.35.7-stable.zip" -OutFile $zip
Expand-Archive -Path $zip -DestinationPath E:\dev -Force
Remove-Item $zip
E:\dev\flutter\bin\flutter.bat --version
```

---

## الخطوة 2 — إضافة Flutter إلى PATH (مرة واحدة فقط)

```powershell
# أضف المسار لحسابك (لا يحتاج مدير)
[Environment]::SetEnvironmentVariable(
  "Path",
  $env:Path + ";" + "E:\dev\flutter\bin",
  "User"
)

# أغلق PowerShell وافتحه من جديد، ثم تحرّك:
flutter --version
```

> لماذا الإغلاق؟ متغيّر PATH لا يتحدّث في الجلسة الحالية. بعد فتح نافذة جديدة سيعمل `flutter` من أي مكان.

**تحقق سريع بديل دون إعادة التشغيل:**

```powershell
E:\dev\flutter\bin\flutter.bat --version
```

---

## الخطوة 3 — فحص البيئة

```powershell
flutter doctor -v
```

المتوقع: علامة ✓ على **Flutter** و **Chrome**. أي علامة ✗ أخرى (Android Studio / Visual Studio) **لا تهمنا الآن** — نحن نجرّب في المتصفح.

إن أردت لاحقاً بناء APK على جهازك ستحتاج Android Studio (سنرجعه حين نصل إلى الهاتف).

---

## الخطوة 4 — الوصول إلى مجلد التطبيق الصحيح

لم أنشئ `medigo-main`، ولا أعرف كيف وصل إلى جهازك. تأكد أولاً أين استنسخت المستودع:

```powershell
# ابحث عن مجلد doctor-calendar على القرص E
Get-ChildItem -Path E:\ -Directory -Recurse -Filter "doctor-calendar" -ErrorAction SilentlyContinue | Select-Object FullName
```

**ثم اذهب إلى:**

```powershell
cd E:\projects\CliniTime\...\platform_smart_time\doctor-calendar
```

(استبدل `...` بالمسار الذي ظهر في نتائج البحث)

للتحقق أنك في المكان الصحيح:

```powershell
# يجب أن ترى ملف pubspec.yaml
Get-ChildItem pubspec.yaml
```

**لو لم تجد الاستنساخ أصلاً، استنسخ من جديد:**

```powershell
cd E:\projects\CliniTime
git clone https://github.com/khaledction/platform_smart_time.git
cd platform_smart_time\doctor-calendar
```

---

## الخطوة 5 — التشغيل

```powershell
flutter pub get
flutter run -d chrome
```

سيطبع Flutter سطراً مثل:

```
Launching lib\main.dart on Chrome in debug mode...
```

ثم يفتح Chrome على رابط من نوع `http://localhost:XXXXX`. إن لم يفتح تلقائياً انسخ الرابط يدوياً.

**لإيقاف التشغيل:** في نفس الطرفية اضغط `q` ثم Enter.

**أو:** أغلق Chrome واعد الأمر مرة أخرى لاحقاً.

---

## الخطوة 6 — إن ظهرت أخطاء

| الخطأ | المعنى | الحل |
|---|---|---|
| `flutter not recognized` | PATH لم يتحدّث | أغلق PowerShell كلياً وافتحه من جديد |
| `ExecutePackage failed` / Windows Defender | الملف مقفل | تشغيل PowerShell كمسؤول ثم `flutter doctor` |
| `pub get failed` | لا إنترنت أو حجب | تحقق من الاتصال، أعد `flutter pub get` |
| `SocketException` أو timeout | حجب الحزم | جرّب شبكة أخرى |
| `No devices found` | Chrome غير مكتشف | `flutter config --enable-web` ثم `flutter devices` |

---

## الخطأ الشائع عند المستخدمين: تشغيل الأمر في مجلد خاطئ

الناتج:

```
Error: No pubspec.yaml file found.
```

الإصلاح: أنت خارج مجلد التطبيق. عد إلى المسار الذي فيه `pubspec.yaml` (كما في الخطوة 4).

---

## 🔧 كيف أضيف Flutter إلى PATH؟ (شرح مفصّل)

### قبل أي شيء: تأكد أن Flutter موجود فعلاً

```powershell
Test-Path "E:\dev\flutter\bin\flutter.bat"
```

- ظهر **True** ← الملف موجود، تابع إلى إضافة PATH.
- ظهر **False** ← لم يكتمل التنزيل/الاستخراج. عد إلى الخطوة 1.

---

### الطريقة أ) بواجهة ويندوز (الأوضح، مرة واحدة)

1. اضغط **Win + R** على لوحة المفاتيح.
2. اكتب `sysdm.cpl` ثم **Enter** — تفتح نافذة «خصائص النظام».
3. اذهب إلى تبويب **Advanced** (خيارات متقدّمة).
4. اضغط زر **Environment Variables…** (متغيّرات البيئة) في الأسفل.
5. في القسم **العُلوي** «User variables for <اسمك>» — **وليس** السفلي (System variables):
   - حدّد المتغيّر **`Path`** بضغطة واحدة.
   - اضغط **Edit…** (تعديل).
6. اضغط **New** (جديد) في القائمة اليمنى.
7. الصق السطر التالي بالضبط:

```
E:\dev\flutter\bin
```

8. اضغط **OK** ← ثم **OK** ← ثم **OK** (ثلاث مرات، كل نافذة على حدة).

> ⚠️ لا تحذف أي سطر موجود في القائمة. فقط أضف سطراً جديداً في الأسفل.
> ⚠️ أضف مسار **`\bin`** وليس مجلد `flutter` نفسه.

9. **أغلق كل نوافذ PowerShell المفتوحة** وافتح نافذة جديدة (هذه الخطوة إلزامية).

10. تحقّق:

```powershell
where.exe flutter
flutter --version
```

المتوقع في الأول: `E:\dev\flutter\bin\flutter.bat`
والمتوقع في الثاني: `Flutter 3.35.7 • channel stable`

---

### الطريقة ب) أمر واحد في PowerShell (أسرع)

```powershell
[Environment]::SetEnvironmentVariable("Path", $env:Path + ";E:\dev\flutter\bin", "User")
```

ثم:

```powershell
# تحقّق أن السطر أُضيف فعلاً (اقرأ آخر 3 أسطر)
[Environment]::GetEnvironmentVariable("Path", "User") -split ';' | Select-Object -Last 3
```

ثم **أغلق PowerShell وافتحه من جديد**، وأعد:

```powershell
flutter --version
```

---

### إن أردت تجربة فورية بدون إضافة PATH

يمكنك دائماً استدعاء Flutter بمساره الكامل:

```powershell
E:\dev\flutter\bin\flutter.bat pub get
E:\dev\flutter\bin\flutter.bat run -d chrome
```

هذا يعمل فوراً بلا أي تعديل على النظام — مفيد للتجربة السريعة.

---

### التراجع (حذف السطر إن أخطأت)

**بالواجهة:** نفس المسار (Win+R ← `sysdm.cpl` ← Advanced ← Environment Variables) ← select `Path` ← Edit ← حدّد سطر `E:\dev\flutter\bin` ← **Delete** ← OK ثلاث مرات.

**بالأمر:**

```powershell
$p = [Environment]::GetEnvironmentVariable("Path", "User")
$new = ($p -split ';' | Where-Object { $_ -ne 'E:\dev\flutter\bin' }) -join ';'
[Environment]::SetEnvironmentVariable("Path", $new, "User")
```

---

### أخطاء شائعة في هذه الخطوة

| المشكلة | السبب | الحل |
|---|---|---|
| `flutter` ما زال غير معروف | لم تُغلق PowerShell | أغلق **كل** النوافذ وافتح جديدة |
| أضفت السطر في **System** بدل **User** | يحتاج صلاحيات مدير | الأفضل User؛ إن استخدمت System شغّل PowerShell كمسؤول |
| أضفت `E:\dev\flutter` بدل `E:\dev\flutter\bin` | مسار ناقص | احذف السطر وأضف الصحيح مع `\bin` |
| المسار مختلف عندك | استخرجت في مكان آخر | استخدم المسار الذي يظهر في نتيجة `Test-Path` |
| النسخة قديمة بعد التحديث | PATH يشير لنسخة ثم استُبدلت | أعد التحقق بـ `where.exe flutter` |

---

## ✅ بعد نجاح تشغيل Flutter (قائمة الأوامر ظهرت)

إن رأيت قائمة أوامر Flutter مثل `flutter create`, `flutter run`… فالتثبيت نجح.
اتبع التالي بالترتيب، في **نفس** نافذة PowerShell:

### 1) اجعل الأمر `flutter` متاحاً الآن (بدون إعادة تشغيل)

```powershell
$env:Path += ";E:\dev\flutter\bin"
flutter --version
flutter devices
```

- `flutter --version` يجب أن يعرض نسخة 3.35.x.
- `flutter devices` يجب أن يعرض **Chrome** ضمن الأجهزة. إن لم يظهر، لا مشكلة — سنستخدم خيار `web-server`.

### 2) اذهب إلى مجلد التطبيق (وليس medigo-main)

```powershell
Get-ChildItem -Path E:\projects\CliniTime -Directory -Recurse -Filter "doctor-calendar" -ErrorAction SilentlyContinue | Select-Object -ExpandProperty FullName
```

انسخ المسار الظاهر ثم:

```powershell
cd "المسار-الذي-نسخته"
Get-ChildItem pubspec.yaml    # يجب أن يظهر pubspec.yaml فقط
```

### 3) نزّل الحزم

```powershell
flutter pub get
```

> إن ظهر `Got socket error ... pub.dev` (مثل ما رأيته أثناء تثبيت Flutter) — هذا اضطراب شبكة مؤقت، **أعد الأمر**؛ غالباً ينجح في المحاولة الثانية.

بديل عند تكرار فشل الشبكة (مرايا):

```powershell
$env:PUB_HOSTED_URL = "https://pub.flutter-io.cn"
$env:FLUTTER_STORAGE_BASE_URL = "https://storage.flutter-io.cn"
flutter pub get
```

### 4) شغّل التطبيق

**الخيار أ — متصفح Chrome تلقائياً:**

```powershell
flutter run -d chrome
```

سيفتح Chrome على التطبيق. أغلق Chrome لإنهاء الجلسة، أو اضغط `q` في الطرفية.

**الخيار ب — إن لم يُكتشف Chrome (أو تريد رابطاً تفتحه أنت):**

```powershell
flutter run -d web-server --web-port=8081 --web-hostname=127.0.0.1
```

سيعرض سطراً مثل `lib\main.dart is being served at http://127.0.0.1:8081` — افتحه في أي متصفح.

### 5) أول تجربة

افتح `TRIAL.md` واتبع الخطوات: اسم العيادة والطبيب ← موعدان بنفس الوقت ← تعارض ← «تمت الزيارة» بمبلغ ← تذكير واتساب.

> بيانات نسخة Chrome محلية في المتصفح. للبدء من جديد: نافذة Incognito، أو احذف مفاتيح `flutter.ct_*` من Local Storage في أدوات المطوّر.
