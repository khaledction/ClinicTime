# 🎯 أمر واحد — انسخ والصق كما هو

> ## أولاً: سبب فشل كل المحاولات السابقة
>
> **لم تنزّل الملف بعد.** رسالة `The path ... either does not exist` تعني أن ملف ZIP غير موجود في Downloads.
> أوامر `Expand-Archive` لا تنزّل شيئاً — هي تفكّ ملفاً موجوداً فقط.
>
> تحقّق من ذلك بنفسك: افتح `C:\Users\kh\Downloads` في مستكشف الملفات — لن تجد `doctor-calendar-source.zip`.

---

## الحل: أمر واحد يعمل كل شيء

افتح **PowerShell جديد** والصق هذا كاملاً (مع تعديل مسار المشروع إن اختلف):

```powershell
# ============== إعدادات ==============
$ProjectDir = "E:\projects\CliniTime\doctor-calendar"
$ZipUrl = "https://github.com/khaledction/platform_smart_time/releases/download/second-update/doctor-calendar-source.zip"
# =====================================

# 1) أنشئ المجلد ونظّفه
New-Item -ItemType Directory -Force $ProjectDir | Out-Null
Get-ChildItem $ProjectDir -ErrorAction SilentlyContinue | Remove-Item -Recurse -Force -ErrorAction SilentlyContinue

# 2) نزّل الملف (مع إعادة المحاولة والاستئناف)
$zip = Join-Path $env:TEMP "doctor-calendar.zip"
if (Test-Path $zip) { Remove-Item $zip -Force }
curl.exe -L --retry 5 --retry-delay 3 -o $zip $ZipUrl

# 3) تأكيد أن التنزيل نجح (يجب أن يكون فوق 2,000,000)
$size = (Get-Item $zip).Length
Write-Host "Downloaded: $size bytes" -ForegroundColor Cyan
if ($size -lt 2000000) { Write-Host "FAILED: download incomplete" -ForegroundColor Red; return }

# 4) فك الضغط
Expand-Archive -Path $zip -DestinationPath $ProjectDir -Force

# 5) ادخل وشغّل
cd $ProjectDir
Write-Host "pubspec.yaml exists: $(Test-Path pubspec.yaml)" -ForegroundColor Green
flutter pub get
flutter run -d chrome
```

---

## ماذا يحدث في كل سطر

| الخطوة | ماذا تفعل | النتيجة المتوقعة |
|---|---|---|
| 1 | ينشئ `E:\projects\CliniTime\doctor-calendar` وينظّف محتواه | مجلد فارغ |
| 2 | يُنزّل عبر `curl.exe` (**ليس** Invoke-WebRequest) | `Downloaded: 2582781 bytes` |
| 3 | يتحقق من الحجم ويرفض الملفات الناقصة | لو أقل من 2 MB يتوقف |
| 4 | يفك الضغط | `pubspec.yaml`, `lib\`, `assets\`, `web\` |
| 5 | `Test-Path` ثم `pub get` ثم `run` | `True` ثم تثبيت الحزم ثم فتح Chrome |

---

## لماذا `curl.exe` وليس `Invoke-WebRequest`؟

- `Invoke-WebRequest` في PowerShell 5.1 يفشل مع الشبكات البطيئة/المتقطعة (`The operation has timed out`).
- `curl.exe` موجود **مدمجاً في ويندوز 10/11** — لا تنزيل إضافي.
- `--retry 5` يعيد المحاولة تلقائياً عند انقطاع الشبكة.

للتأكد أنه موجود عندك:

```powershell
curl.exe --version
```

---

## إن أردت خطوات منفصلة بدل الأمر الواحد

```powershell
# 1) نزّل
curl.exe -L --retry 5 -o "$env:TEMP\doctor-calendar.zip" "https://github.com/khaledction/platform_smart_time/releases/download/second-update/doctor-calendar-source.zip"

# 2) تحقّق من الحجم (يجب ~2.5 MB)
(Get-Item "$env:TEMP\doctor-calendar.zip").Length

# 3) فك الضغط
New-Item -ItemType Directory -Force E:\projects\CliniTime\doctor-calendar | Out-Null
Expand-Archive -Path "$env:TEMP\doctor-calendar.zip" -DestinationPath E:\projects\CliniTime\doctor-calendar -Force

# 4) ادخل وتحقّق
cd E:\projects\CliniTime\doctor-calendar
Test-Path pubspec.yaml

# 5) حزم وشغّل
flutter pub get
flutter run -d chrome
```

---

## التحقق قبل التشغيل (القاعدة الذهبية)

```powershell
Get-Location
Test-Path pubspec.yaml, lib\main.dart, assets\fonts\Cairo.ttf
```

يجب:
```
Path
----
E:\projects\CliniTime\doctor-calendar
True
True
True
```

---

## إن لم يعمل curl.exe

بديل 1 — تنزيل من المتصفح:
> افتح هذا الرابط في Chrome/Edge، سيُحمَّل تلقائياً إلى Downloads:
> `https://github.com/khaledction/platform_smart_time/releases/download/second-update/doctor-calendar-source.zip`
> ثم أعد الخطوة 3 فما بعدها.

بديل 2 — git:
```powershell
git --version
git clone https://github.com/khaledction/platform_smart_time.git E:\projects\CliniTime\platform_smart_time
cd E:\projects\CliniTime\platform_smart_time\doctor-calendar
flutter pub get
flutter run -d chrome
```

---

## أو تخطَّ كل هذا — جرّب من داخل المحادثة

المعاينة تعمل الآن في Live Preview بجانب المحادثة. لا تنزيل، لا شبكة، لا أوامر.
لو هدفك **الحكم على التطبيق**، المعاينة تكفي تماماً — وثبّت APK على الهاتف لاحقاً للتجربة الحقيقية.
