# 🚀 حل الشبكة — ثلاث طرق، واحدة منها ستنجح

> مشكلتك الأخيرة ليست في الأوامر: **التنزيل انقطع** فبقي ملف ZIP ناقصاً (لهذا فشل `Expand-Archive` برسالة «End of Central Directory record could not be found»).

---

## الطريقة 1 — ملف صغير 2.5 MB فقط (أسرع تحميلاً من 27 MB)

حمّل مباشرة من المتصفح هذا الرابط (جرّبه — لا يحتاج PowerShell):

```
https://github.com/khaledction/platform_smart_time/releases/download/second-update/doctor-calendar-source.zip
```

> حجمه **2.5 MB** فقط، ويحتوي التطبيق كاملاً. اختبرته: فكّ ضغط + `pub get` + `analyze` + 6/6 اختبارات ✅

بعد التنزيل:

```powershell
cd E:\projects\CliniTime
Expand-Archive -Path "$env:USERPROFILE\Downloads\doctor-calendar-source.zip" -DestinationPath "E:\projects\CliniTime\doctor-calendar" -Force
cd E:\projects\CliniTime\doctor-calendar
Test-Path pubspec.yaml     # يجب: True
flutter pub get
flutter run -d chrome
```

### إن انقطع التنزيل مرة أخرى — استخدم curl مع الاستئناف

PowerShell القديم (5.1) سيء في التنزيلات الكبيرة/البطيئة. جرّب:

```powershell
cd E:\projects\CliniTime
curl.exe -L --retry 5 --retry-delay 3 -C - -o doctor-calendar.zip "https://github.com/khaledction/platform_smart_time/releases/download/second-update/doctor-calendar-source.zip"
```

- `--retry 5` يعيد المحاولة تلقائياً
- `-C -` يكمل من حيث توقف (استئناف)
- `curl.exe` موجود أصلاً في ويندوز 10/11

ثم:

```powershell
Expand-Archive -Path doctor-calendar.zip -DestinationPath .\doctor-calendar -Force
cd .\doctor-calendar
Test-Path pubspec.yaml
```

---

## الطريقة 2 — APK جاهز على الهاتف (بلا Flutter ولا بناء)

```
https://github.com/khaledction/platform_smart_time/releases/download/second-update/ClinicTime-DoctorCalendar-v1.0.0.apk
```

نزّله على هاتفك وثبّته. هذا هو التطبيق الحقيقي — لا يحتاج حاسوباً.

---

## الطريقة 3 — المعاينة داخل المحادثة (بلا أي تنزيل)

لوحة **Live Preview** بجانب المحادثة ← «ClinicTime Calendar — معاينة ويب». تفتح فوراً.

---

## أخطاء شائعة وحلولها

| الرسالة | السبب | الحل |
|---|---|---|
| `The operation has timed out` | شبكة بطيئة / GitHub محجوب أحياناً | curl مع `--retry` (أعلاه) |
| `End of Central Directory record could not be found` | ملف ZIP ناقص من تنزيل منقطع | احذف الملف وأعد التنزيل مع `-C -` |
| `Cannot find path ...doctor-calendar` | الاستخراج فشل سابقاً فلا مجلد | حلّ مشكلة ZIP أولاً |
| `Expected to find project root` | لست في مجلد فيه pubspec.yaml | `cd` إلى مجلد التطبيق |

---

## للتحقق أن كل شيء سليم قبل التشغيل

```powershell
cd E:\projects\CliniTime\doctor-calendar
Test-Path pubspec.yaml, lib\main.dart, assets\fonts\Cairo.ttf, web\index.html
```

يجب أن تطبع أربعة أسطر **True**.

ثم:

```powershell
flutter pub get
flutter run -d chrome
```

---

## ملاحظة عن git

إن كان `git` مثبتاً عندك فهو أنسب من كل ما سبق:

```powershell
git --version
git clone https://github.com/khaledction/platform_smart_time.git E:\projects\CliniTime\platform_smart_time
cd E:\projects\CliniTime\platform_smart_time\doctor-calendar
flutter pub get
flutter run -d chrome
```
