# 🚀 دليل تشغيل ClinicTime — كل الطرق

اختر الطريقة الأنسب لك:

| الطريقة | الأفضل لـ | الوقت | ما تحتاجه |
|---|---|---|---|
| **1. ملف واحد في المتصفح** | رؤية النظام الآن فوراً | 5 ثوانٍ | متصفح فقط |
| **2. نسخة الويب من التطبيق** | تجربة تطبيق Flutter كما هو | دقيقة | بايثون أو سيرفر محلي |
| **3. تثبيت APK على الجوال** | التجربة الحقيقية | دقيقة | هاتف أندرويد |
| **4. تشغيل كامل في وضع التطوير** | التعديل على الكود | 5 دقائق | Flutter SDK |
| **5. أداة توليد التراخيص** | إصدار أكواد لمشتركين | 30 ثانية | بايثون |

---

## ⚡ الطريقة 1: ملف واحد — الأسرع (5 ثوانٍ)

افتح الملف التالي مباشرة في أي متصفح (دبل كليك):

```
doctor-booking-system/clinic-app/index.html
```

ثم اضغط زر **«⚡ تجربة سريعة (ترخيص تجريبي)»** — يدخل مباشرة إلى نظام الحجز.
كل شيء يعمل دون إنترنت ودون تثبيت أي شيء.

> هذا نموذج HTML واحد يحتوي: التفعيل، قائمة الأطباء، حجز المواعيد، «مواعيدي»، الإلغاء، والتخزين المحلي.

---

## 🌐 الطريقة 2: نسخة الويب من تطبيق Flutter

هذه نفس شاشات تطبيق الموبايل (Flutter) لكن تعمل في المتصفح.

```bash
cd doctor-booking-system/dist/web-preview

# بايثون (مثبّت على كل الأنظمة تقريباً)
python3 -m http.server 8080
```

ثم افتح في المتصفح: **http://localhost:8080**

**بديل بدون بايثون** — أي سيرفر ثابت:
```bash
npx serve -l 8080 .        # يحتاج Node.js
# أو
php -S localhost:8080      # يحتاج PHP
```

**التفعيل:** انسخ معرّف الجهاز الظاهر (يبدأ بـ `WEB-`) وولّد له كوداً:
```bash
cd doctor-booking-system/license-tool
python3 license_generator.py --license --device-id "WEB-XXXXXXXX" --expiry 2027-12-31
```

---

## 📱 الطريقة 3: تثبيت التطبيق على الجوال

1. انقل الملف إلى الهاتف (كيبل / واتساب / Google Drive / أي وسيلة):
   ```
   doctor-booking-system/dist/clinictime-v1.0.0.apk
   ```
2. افتح الملف من الهاتف → اضغط **تثبيت**.
3. إن ظهر تحذير «تثبيت من مصادر غير معروفة» → **السماح** (طبيعي لأنه خارج Google Play).
4. افتح التطبيق **ClinicTime**.
5. الشاشة الأولى = التفعيل. اضغط أيقونة النسخ بجانب معرّف الجهاز، وأرسل المعرّف لنفسك، ثم:
   ```bash
   cd doctor-booking-system/license-tool
   python3 license_generator.py --register --device-id "ANDROID-xxxxxxxx" --clinic "عيادتي" --months 12
   ```
6. الصق الكود في التطبيق → **تفعيل التطبيق** → يفتح النظام.

> **متطلبات:** أندرويد 7 أو أحدث، معالج arm64 (كل الهواتف الحديثة).
> **ترخيص تجريبي جاهز:** إن أردت تجربة سريعة دون توليد كود، استخدم معرّف الجهاز `DEMO-DEVICE-001`
> مع الكود الموجود في `license-tool/demo_license.txt` (صالح حتى 2027-11-28).

---

## 💻 الطريقة 4: تشغيل الكود في وضع التطوير

### المتطلبات

| الأداة | الإصدار | الرابط |
|---|---|---|
| Flutter SDK | 3.35+ | https://flutter.dev |
| Android Studio أو VS Code | أي حديث | — |
| Java JDK | 17 أو 21 | — |

تحقق من التثبيت:
```bash
flutter doctor
```

### التشغيل

```bash
cd doctor-booking-system/flutter-app
flutter pub get                 # تنزيل الحزم (مرة واحدة)
flutter devices                 # عرض الأجهزة المتاحة
flutter run                     # تشغيل على الجهاز/المحاكي المحدد
```

أوامر مفيدة:
```bash
flutter run -d chrome            # تشغيل في المتصفح
flutter run -d <device-id>       # جهاز محدد
flutter hot-reload               # داخل التطبيق: اضغط r لتحديث فوري
flutter analyze                  # فحص الكود
flutter test                     # تشغيل الاختبارات
```

### البناء للإصدار

```bash
flutter build apk --release               # APK (كل المعماريات)
flutter build apk --split-per-abi         # APK أصغر لكل معمارية
flutter build appbundle                   # AAB لمتجر Google Play
flutter build web                         # نسخة الويب
flutter build ios                         # iOS (يتطلب macOS + Xcode)
```

---

## 🔐 الطريقة 5: أداة توليد التراخيص

```bash
cd doctor-booking-system/license-tool
pip install -r requirements.txt        # مرة واحدة
```

### إصدار ترخيص لعيادة

```bash
# تسجيل عيادة جديدة + إصدار الكود + حفظها في السجل
python3 license_generator.py --register --device-id "ANDROID-abc123" --clinic "عيادة النور" --months 12
```

### أوامر أخرى

```bash
python3 license_generator.py --list                      # عرض كل المشتركين وحالتهم
python3 license_generator.py --renew "عيادة النور" --months 12   # تجديد
python3 license_generator.py --verify "الكود"            # التحقق من كود
python3 license_generator.py --export-csv                # تصدير إلى Excel
python3 license_generator.py --demo                      # ترخيص تجريبي
python3 license_generator.py --gen-keys                  # توليد مفاتيح جديدة (⚠️ اقرأ التحذير)
```

---

## 🧪 التحقق من أن كل شيء سليم

```bash
# اختبارات التحقق من الترخيص (6 اختبارات)
cd doctor-booking-system/flutter-app && flutter test

# اختبارات خوارزمية التشفير في المتصفح (5 اختبارات)
cd doctor-booking-system/license-tool && node test_verify.js
```

---

## ⚠️ ملاحظات مهمة

**قاعدة البيانات (Supabase):**
- التطبيق مصمم ليعمل على Supabase، لكن **مشروع Supabase الموروث من النسخة الأصلية لم يعد متاحاً**.
- لذلك أضفت **وضع البيانات المحلية**: 6 تخصصات و6 أطباء + حفظ المواعيد محلياً على الجهاز.
- التطبيق يتحول تلقائياً للوضع المحلي إذا لم تتصل قاعدة البيانات — وكل التنقل والحجز يعمل.
- لتشغيله على قاعدة بياناتك: أنشئ مشروع Supabase، شغّل `flutter-app/supabase_schema.sql`، وضع بيانات الاتصال في `flutter-app/.env`.

**رسائل تظهر عند التشغيل دون اتصال** (في سجل التصحيح فقط، لا تؤثر على الاستخدام):
```
Supabase init failed: ...
Error loading data: Null check operator used on a null value
```
هذه طبيعية — التطبيق ينتقل للبيانات المحلية بعده مباشرة.

**كلمة سر ملف التوقيع** موجودة في `flutter-app/android/key.properties` (غير مرفوع للمستودع للأمان) — احتفظ بها في مدير كلمات مرور.

**أزرار شاشة الترحيب (Onboarding)** لا تستجيب في المعاينة عبر المتصفح بلا واجهة (headless) — هذا قيد أداة الاختبار وليس التطبيق؛ تعمل طبيعياً في المتصفح العادي وعلى الجوال.
