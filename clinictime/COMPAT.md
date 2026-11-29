# ⚙️ خطأ إصدار Dart — الحل

## رسالتك

```
The current Dart SDK version is 3.8.1.
Because clinictime requires SDK version ^3.9.2, version solving failed.
You can try: Flutter SDK version 3.50.1.
```

## المعنى

| العنصر | إصدارك | يحتاجه المشروع |
|---|---|---|
| Flutter | **3.32.x** | 3.35+ |
| Dart | **3.8.1** | 3.9.2+ |

المشروع بُني ببيئة Flutter 3.35.5، ونسختك أقدم بثلاث إصدارات.

---

## الحل 1 — الأسرع: حزمة التوافق (لا ترقية، لا انتظار)

في لوحة **Files** بجانب المحادثة: حمّل **`clinictime-compat.zip`** (1.5 MB).

ثم:

```powershell
cd E:\projects\CliniTime
Remove-Item -Recurse -Force .\workspace\ClinicTime -ErrorAction SilentlyContinue

Expand-Archive -Path "$env:USERPROFILE\Downloads\clinictime-compat.zip" `
               -DestinationPath "E:\projects\CliniTime\workspace\ClinicTime\clinictime" -Force

cd E:\projects\CliniTime\workspace\ClinicTime\clinictime
Test-Path pubspec.yaml     # True

flutter pub get
flutter run -d chrome
```

**ما تغيّر في هذه الحزمة (ولا شيء غير ذلك):**

| التغيير | السبب |
|---|---|
| `sdk: ^3.9.2` → `^3.5.0` | يقبل Dart 3.8.1 |
| `withValues(alpha:)` → ألوان hex ثابتة | نفس الشكل بلا تحذيرات |
| **`activeThumbColor` محذوف + `switchTheme` صريح** | **غير موجود قبل Flutter 3.35** |
| بلا `pubspec.lock` | يُحسب على إصدارك |

✅ **كل الميزات موجودة** — التعارض، الدفع، التذكير، الإعدادات الجديدة، المبالغ السريعة.
✅ **مُتحقَّق منها**: `pub get` + `analyze` نظيف + **10/10** اختبارات.

---

## الحل 2 — ترقية Flutter (الأفضل على المدى الطويل)

نسختك الحالية في `E:\dev\flutter`. إن كانت مثبتة من ZIP (لا git):

```powershell
# احتفظ بنسخة من الإعدادات
Copy-Item E:\dev\flutter E:\dev\flutter-old -Recurse

# نزّل الإصدار الجديد
$zip = "$env:TEMP\flutter-new.zip"
curl.exe -L --retry 5 -o $zip "https://storage.googleapis.com/flutter_infra_release/releases/stable/windows/flutter_windows_3.35.7-stable.zip"

# استخرجه (يحل مكان القديم)
Remove-Item -Recurse -Force E:\dev\flutter
Expand-Archive -Path $zip -DestinationPath E:\dev -Force

E:\dev\flutter\bin\flutter.bat --version
```

> 🔴 **لاحظ:** PATH يشير إلى `E:\dev\flutter\bin` — لن تحتاج تعديله، ما دام المسار نفسه.

إن كانت مثبتة عبر git:

```powershell
cd E:\dev\flutter
git fetch --tags
git checkout 3.35.7
flutter --version
flutter doctor
```

---

## الحل 3 — لا تشغّل Flutter أصلاً

إن هدفك **تجربة التطبيق** لا تعديل الكود:

**APK على الهاتف** — لا يحتاج Flutter ولا حاسوباً:

```
https://github.com/khaledction/ClinicTime/releases/download/third-update/ClinicTime-v1.1.0.apk
```

**أو معاينة الويب** — تعمل الآن بجانبك في Live Preview.

---

## فرق مهم: أي نسخة تستخدم؟

| الحزمة | لمن |
|---|---|
| `clinictime-source.zip` | Flutter 3.35+ (الرسمية) |
| **`clinictime-compat.zip`** | **Flutter 3.28 – 3.34 (نسختك)** |
| `ClinicTime-v1.1.0.apk` | الهاتف مباشرة |

---

## ملاحظة على `flutter run -d chrome`

بعد نجاح `pub get`:

- إن لم يفتح Chrome: `flutter devices` للتحقق
- أو: `flutter run -d web-server --web-port=8081 --web-hostname=127.0.0.1`
- أول تشغيل يأخذ 3–8 دقائق (بناء الويب لأول مرة)
