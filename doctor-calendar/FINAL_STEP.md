# ✅ خطوة واحدة باقية — و Flutter جاهز

## حالة جهازك الآن

| العنصر | الحالة |
|---|---|
| Flutter | ✅ مثبّت في `E:\dev\flutter` |
| PATH | ✅ دائم — `where.exe flutter` يجده في أي نافذة جديدة |
| شبكة GitHub | ❌ **محجوبة** (`Could not resolve host: github.com`) |
| ملفات المشروع | ⬅️ **ناقصة** — يجب تنزيلها من لوحة الملفات |

---

## 🎯 الطريقة الأولى: من لوحة الملفات (مضمونة، بلا شبكة GitHub)

1. افتح **لوحة الملفات (Files)** بجانب المحادثة.
2. اضغط **`doctor-calendar.zip`** (2.5 MB) ← تحميل.
   - سيُحفظ عادةً في: `C:\Users\kh\Downloads\doctor-calendar.zip`
3. ثم في PowerShell:

```powershell
Expand-Archive -Path "$env:USERPROFILE\Downloads\doctor-calendar.zip" `
               -DestinationPath "E:\projects\CliniTime\doctor-calendar" -Force

cd E:\projects\CliniTime\doctor-calendar
Test-Path pubspec.yaml          # يجب: True

flutter pub get
flutter run -d chrome
```

> إن كان اسم الملف عند التنزيل مختلفاً (مثل `doctor-calendar (1).zip`)، عدّل المسار في الأمر.

---

## 🎯 الطريقة الثانية: بدون تنزيل أصلاً (الأسرع للحكم على التطبيق)

**المعاينة تعمل الآن** (تحقّقت: HTTP 200).

اذهب إلى لوحة **Live Preview** بجانب المحادثة ← «ClinicTime Calendar — معاينة ويب».
ثم اتبع `TRIAL.md` خطوة بخطوة.

---

## 🎯 الطريقة الثالثة: على الهاتف (الأقرب للواقع)

من **لوحة الملفات** حمّل **`ClinicTime-DoctorCalendar-v1.0.0.apk`** (19 MB):

- انقله إلى الهاتف (كابل USB أو Google Drive أو أي طريقة أخرى)
- افتحه على الهاتف ← اسمح بـ «تثبيت من مصدر غير معروف»
- شغّله ← اسم العيادة والطبيب ← العملة ← ابدأ

---

## 💡 البديل إن كان GitHub ضرورياً لاحقاً

شغّل VPN على الحاسوب، ثم:

```powershell
curl.exe -L --retry 3 --retry-delay 3 -o "$env:USERPROFILE\Downloads\doctor-calendar.zip" "https://github.com/khaledction/platform_smart_time/releases/download/second-update/doctor-calendar-source.zip"
```

---

## ماذا تتوقع من أول تشغيل

```
$ flutter pub get
Resolving dependencies...
Got dependencies!          ← ناجح

$ flutter run -d chrome
Launching lib\main.dart on Chrome in debug mode...
Compiling lib\main.dart for the Web...
✓ Built build\web
```
ثم يفتح Chrome على التطبيق مباشرة.

**إن ظهر `No devices found`:**

```powershell
flutter run -d web-server --web-port=8081 --web-hostname=127.0.0.1
```
ثم افتح `http://127.0.0.1:8081`.

---

## ولا تنس: نسخة الويب والهاتف لا تتزامنان

- بيانات Chrome (نسخة التصحيح) محلية في المتصفح.
- بيانات APK على الهاتف محلية في التطبيق.
- لا ينتقل شيء بينهما — بقصد، لأن التطبيق بلا خادم.
