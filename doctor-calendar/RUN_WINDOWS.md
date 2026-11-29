# ⚡ تشغيل التطبيق على ويندوز — من الصفر (مضمون)

> حالة جهازك الآن: Flutter ✅ مثبّت ويعمل — لكن **ملفات التطبيق غير موجودة عندك**.
> `Get-ChildItem ... doctor-calendar` لم يُرجع أي نتيجة، و `E:\projects\dev` مجلد فارغ.

اختر أحد المسارات الثلاثة. **المسار 1 هو الأسرع ويلغي الحاجة لكل ما يلي.**

---

## المسار 1 — المعاينة داخل المحادثة (صفر إعداد) ✅

انظر إلى لوحة **Live Preview** بجانب المحادثة ← «ClinicTime Calendar — معاينة ويب».
لا تنزيل، لا أوامر، لا Flutter. تفتح وتجرّب فوراً حسب `TRIAL.md`.

> مناسب للحكم على الشكل والتدفق. النسخة الحقيقية على الهاتف هي APK (المسار 3).

---

## المسار 2 — تشغيله على حاسوبك (ZIP، بدون git)

### 1) نزّل المستودع كملف ZIP

```powershell
New-Item -ItemType Directory -Force E:\projects\CliniTime | Out-Null
$zip = "E:\projects\CliniTime\platform_smart_time.zip"
Invoke-WebRequest -Uri "https://codeload.github.com/khaledction/platform_smart_time/zip/refs/heads/main" -OutFile $zip
```

> الحجم ~27 MB. لو رفض `Invoke-WebRequest` لأي سبب، حمّله من المتصفح مباشرة:
> `https://github.com/khaledction/platform_smart_time/archive/refs/heads/main.zip`

### 2) استخرجه

```powershell
Expand-Archive -Path $zip -DestinationPath E:\projects\CliniTime -Force
```

ستحصل على مجلد باسم:

```
E:\projects\CliniTime\platform_smart_time-main\
```

### 3) ادخل إلى مجلد التطبيق بالضبط

```powershell
cd E:\projects\CliniTime\platform_smart_time-main\doctor-calendar
```

### 4) تأكّد أنك في المكان الصحيح (خطوة لا تتخطّاها)

```powershell
Get-Location
Test-Path pubspec.yaml
```

المتوقع:
```
Path
----
E:\projects\CliniTime\platform_smart_time-main\doctor-calendar
True
```

- إن ظهر **False** ← أنت في مجلد خاطئ، لا تكمل. أعد الخطوة 3.

### 5) نزّل الحزم وشغّل

```powershell
flutter pub get
flutter run -d chrome
```

> أول تشغيل يستغرق دقائق (ينزّل حزم الويب). هذا طبيعي.

**إن لم يُكتشف Chrome:**

```powershell
flutter run -d web-server --web-port=8081 --web-hostname=127.0.0.1
```

ثم افتح الرابط `http://127.0.0.1:8081` الذي سيظهر.

---

## المسار 3 — على الهاتف مباشرة (بدون بناء)

1. افتح صفحة الإصدار:

```
https://github.com/khaledction/platform_smart_time/releases/tag/second-update
```

2. حمّل **`ClinicTime-DoctorCalendar-v1.0.0.apk`** (19.4 MB).
3. انقل الملف إلى الهاتف (كابل USB أو Google Drive) وثبّته.
   - أندرويد قد يطلب «السماح بالتثبيت من هذا المصدر» — اسمح.
4. عند أول تشغيل: اكتب اسم العيادة واسمك، اختر العملة، اضغط «ابدأ الاستخدام».

> هذا هو **الإصدار الحقيقي**. ملف APK مبني لـ arm64 (معظم الهواتف الحديثة).

---

## حلّ سريع للأخطاء التي صادفتها

| الرسالة | المعنى الحقيقي | الحل |
|---|---|---|
| `Expected to find project root in current working directory` | أنت لست داخل مجلد فيه `pubspec.yaml` | `cd` إلى مجلد `doctor-calendar` |
| `No pubspec.yaml file found` | نفس السبب | نفس الحل |
| `E:\projects\dev` | مجلد أنشأته بالخطأ أثناء المحاولة | غير مستخدم — تجاهله أو احذفه |
| `Get-ChildItem ... doctor-calendar` بلا نتيجة | الملفات غير موجودة على القرص | نفّذ المسار 2 (تنزيل ZIP) |

### كيف تعرف مكان التطبيق دائماً؟

المكان الوحيد الصحيح هو المجلد الذي يحتوي:
`pubspec.yaml` + `lib\` + `android\` + `web\`

للتحقق السريع:

```powershell
Test-Path .\pubspec.yaml
```

`True` = أنت في المكان الصحيح.

---

## إن أردت git بدل ZIP (اختياري)

```powershell
git --version          # إن لم يوجد: نزّل Git من git-scm.com
git clone https://github.com/khaledction/platform_smart_time.git E:\projects\CliniTime\platform_smart_time
cd E:\projects\CliniTime\platform_smart_time\doctor-calendar
flutter pub get
flutter run -d chrome
```

ميزة git: `git pull` يجلب أي تحديث أقوم به لاحقاً.
