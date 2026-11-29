# 🏥 ClinicTime — نظام حجز مواعيد العيادات + ترخيص وتفعيل آمن

> 📌 **نقطة الاستقرار:** `first-update` — راجع [FIRST_UPDATE.md](FIRST_UPDATE.md) للتفاصيل وكيفية الرجوع إليها.
> 🔗 [الإصدار على GitHub](https://github.com/khaledction/platform_smart_time/releases/tag/first-update)


نظام متكامل جاهز للبيع، من ثلاثة أجزاء:

| الجزء | الوصف |
|---|---|
| **تطبيق Flutter** (`flutter-app/`) | تطبيق موبايل Android/iOS كامل — حجز مواعيد، أطباء، تخصصات، تقويم، بوابة تفعيل. معرّب بالكامل (RTL + خط Cairo) |
| **أداة التوليد** (`license-tool/`) | تملكها أنت فقط — تولّد المفاتيح، توقّع أكواد التفعيل، تدير المشتركين والتجديد |
| **نسخة الويب** (`dist/web-preview/` + `clinic-app/`) | تجربة فورية في المتصفح دون بناء |

---

## 📦 الملفات الجاهزة

| الملف | الوصف |
|---|---|
| `dist/clinic-app-v1.0.0.apk` | ✅ **APK موقّع جاهز للتثبيت** (Android 7+ / arm64) — ~35MB |
| `dist/web-preview/` | نسخة الويب (نفس التطبيق) — شغّلها بأي سيرفر ثابت |
| `dist/01-activation.png` … | صور الشاشات |
| `clinic-app/index.html` | نموذج ويب خفيف مستقل (HTML واحد) |

**تثبيت APK:** انقل الملف إلى الهاتف → اضغط عليه → اسمح بـ«تثبيت من مصادر غير معروفة» → ثبّت.
> موقّع بشهادة إصدار (`android/clinic-release.jks`) — احتفظ بها، فمفتاح التوقيع ثابت منذ 1.0.0.

---

## 🎨 الهوية البصرية (ClinicTime)

| العنصر | القيمة |
|---|---|
| الاسم التجاري | **ClinicTime** |
| اللوغو | `flutter-app/assets/icon/app_icon_clinictime.png` (1024×1024) |
| اللون الأساسي | `#0E8B8B` فيروزي (مستخرج من اللوغو) |
| التدرّج | `#22A8A8` → `#067070` |
| الخط | Cairo (عربي) |

اللوغو مطبَّق على: أيقونة أندرويد (كل الكثافات) · أيقونة iOS · أيقونة الويب و PWA · شاشة Splash · شاشة التفعيل · الشريط العلوي في النسخة الويب.

> لتغيير اللوغو لاحقاً: استبدل `assets/icon/app_icon_clinictime.png` وشغّل سكربت التوليد في `README` الفرعي أو أعد توليد الأيقونات بالأحجام المطلوبة.

---

## 📁 بنية المشروع

```
doctor-booking-system/
├── README.md
├── dist/                            ← 📦 مخرجات جاهزة (APK + ويب + صور)
├── flutter-app/                     ← 📱 التطبيق الكامل (Flutter)
│   ├── lib/
│   │   ├── main.dart                ← الدخول + بوابة الترخيص + العربية RTL
│   │   ├── core/licensing/          ← الترخيص: معرّف الجهاز، التحقق، الخدمة
│   │   ├── views/activation/        ← شاشة التفعيل
│   │   └── views/ ...               ← الحجز، الأطباء، التقويم، المرضى…
│   ├── supabase_schema.sql          ← مخطط قاعدة البيانات + بيانات تجريبية
│   ├── android/ ios/                ← المنصات (اسم «ClinicTime»، أيقونة، توقيع)
│   ├── assets/                      ← الصور وخط Cairo
│   └── test/                        ← اختبارات التحقق من الترخيص
├── license-tool/                    ← 🔐 أداة التوليد (+ README خاص)
│   ├── license_generator.py
│   ├── private_key.pem              ⚠️ لا تشاركه أبداً
│   ├── public_key.pem               (مضمّن في التطبيق)
│   ├── demo_license.txt             ترخيص تجريبي جاهز
│   └── test_verify.js
└── clinic-app/index.html            ← 🌐 نموذج ويب مستقل
```

---

## 🔄 كيف يعمل الترخيص؟

```
┌─────────────────────────┐        ┌──────────────────────────┐
│  أداة Python (لديك فقط)  │        │  تطبيق ClinicTime (Flutter)   │
│                         │        │                          │
│  المفتاح الخاص 🔒        │        │  المفتاح العام 🔓        │
│        │                │        │        ▲                 │
│        │ توقيع RSA       │        │        │ تحقق محلي        │
│        ▼                │        │        │ (دون إنترنت)      │
│  كود التفعيل ───────────┼───────►│  يعرض Device ID          │
│  (Device ID + تاريخ)    │        │  يتحقق من التوقيع والتاريخ│
└─────────────────────────┘        └──────────────────────────┘
```

1. التطبيق عند أول تشغيل يعرض **معرّف الجهاز (Device ID)**.
2. أنت تُدخل الـ Device ID في أداة Python مع مدة الاشتراك.
3. الأداة توقّع البيانات بالمفتاح الخاص وتنتج **كود تفعيل**.
4. الطبيب يلصق الكود → يتحقق التطبيق محلياً → يعمل فوراً **بدون إنترنت**.
5. عند كل إقلاع يُعاد التحقق — تعديل التخزين المحلي لا يُجدي.

**ترتيب التحقق في التطبيق:** التوقيع الرقمي → مطابقة الجهاز → تاريخ الانتهاء.

**صيغة الكود:** `Base64URL(payload) . Base64URL(signature)`
- `payload` = `{device_id, expiry, issued, plan, clinic}`
- `signature` = RSA PKCS#1 v1.5 + SHA-256

---

## 🚀 التشغيل خطوة بخطوة

### 1) أداة التوليد

```bash
cd license-tool
pip install -r requirements.txt
```

إدارة كاملة للمشتركين:
```bash
# تسجيل عيادة جديدة + إصدار ترخيصها
python license_generator.py --register --device-id "ANDROID-9f2c1a" --clinic "عيادة النور" --months 12

# عرض كل المشتركين (🟢 نشط / 🟡 قريب الانتهاء / 🔴 منتهي)
python license_generator.py --list

# تجديد اشتراك
python license_generator.py --renew "عيادة النور" --months 12

# تصدير إلى CSV (Excel)
python license_generator.py --export-csv
```

توليد مفاتيحك الخاصة (مرة واحدة قبل النشر التجاري):
```bash
python license_generator.py --gen-keys
```
> إن ولّدت مفاتيح جديدة، الصق المفتاح العام الجديد في `flutter-app/lib/core/licensing/license_verifier.dart` (حقل `_jwkN`).

📖 الدليل الكامل: [license-tool/README.md](license-tool/README.md)

### 2) قاعدة البيانات (Supabase)

1. أنشئ مشروعاً على [supabase.com](https://supabase.com).
2. SQL Editor → الصق `flutter-app/supabase_schema.sql` → Run.
3. انسخ Project URL و anon key إلى `flutter-app/.env`.

> المخطط ينشئ `speciality`, `doctor`, `patient`, `appointment` مع 6 أطباء و6 تخصصات تجريبية.

### 3) بناء التطبيق

```bash
cd flutter-app
flutter pub get
flutter run                 # تشغيل على جهاز/محاكي
flutter build apk --release # إصدار أندرويد (arm64)
flutter build appbundle     # للنشر على Google Play (كل المعماريات)
flutter build ios           # يتطلب macOS + Xcode
```

> **التوقيع:** إعدادات التوقيع في `android/key.properties` + `android/clinic-release.jks` (كلمتا السر محفوظتان في `key.properties` غير المرفوع للمستودع — احتفظ بهما في مدير كلمات مرور آمن).
> **بيئات محدودة الذاكرة:** بُني المشروع بنجاح على جهاز 2GB بعد ضبط `android/gradle.properties` وإضافة swap. على جهاز عادي (8GB+) لا تحتاج إعدادات إضافية.

### 4) نسخة الويب

```bash
flutter build web
cd build/web && python3 -m http.server 8080
```

---

## 🔑 بيانات التفعيل التجريبية

| العنصر | القيمة |
|---|---|
| معرّف الجهاز التجريبي | `DEMO-DEVICE-001` |
| كود التفعيل | محتوى `license-tool/demo_license.txt` |
| صالح حتى | 2027-11-28 |

> للتفعيل على جهاز حقيقي: انسخ Device ID من شاشة التفعيل، ثم:
> `python license_generator.py --register --device-id "المعرّف" --clinic "اسم العيادة" --months 12`

---

## 🛡️ الأمان

- **المفتاح الخاص (`private_key.pem`) هو سرّك التجاري.** لا ترفعه إلى Git ولا تضمّنه في التطبيق.
- التطبيق يحتوي **المفتاح العام فقط** — فكّ التطبيق لا يمكّن أحداً من توليد أكواد.
- كل كود مرتبط بجهاز واحد وتاريخ انتهاء؛ أي تعديل في الحمولة أو التوقيع → رفض.
- **مهم:** `ANDROID_ID` يتغيّر إذا تغيّر مفتاح توقيع التطبيق — ثبّت keystore من أول إصدار واحتفظ به.
- للإنتاج: فعّل سياسات RLS مناسبة في Supabase (المخطط الحالي فيه سياسة تجريبية متساهلة).

---

## ✅ الاختبارات

```bash
# Dart: توافق كود Python مع التحقق داخل التطبيق (6 اختبارات)
cd flutter-app && flutter test

# JS: خوارزمية التشفير في المتصفح (5 اختبارات)
cd license-tool && node test_verify.js
```

**نتائج آخر تشغيل:**
- `flutter test` → **6/6 ناجحة**: القبول على الجهاز الصحيح، الرفض على جهاز مختلف، رفض العبث بالحمولة، رفض التوقيع المزوّر، رفض الصيغة الخاطئة، رفض المنتهي.
- `node test_verify.js` → **5/5 ناجحة**: WebCrypto، البديل الاحتياطي، رفض العبث والتزوير، تطابق SHA-256.
- `flutter analyze` → لا أخطاء.
- **اختبار شامل عبر المتصفح:** تفعيل حقيقي بكود مولّد من Python → انتقال تلقائي إلى شاشة الترحيب ✅

---

## 🗺️ خطوات تالية مقترحة

1. **لوحة تحكم للمزوّد** (ويب) لعرض المشتركين وتجديدهم بنقرة.
2. **إشعارات Push** (FCM) للتذكير بالمواعيد.
3. **تطبيق مريض منفصل** يتصل بنفس قاعدة البيانات.
4. **الدفع الإلكتروني** لتجديد الاشتراكات ذاتياً.
5. **تقارير وإحصاءات** للعيادة.
