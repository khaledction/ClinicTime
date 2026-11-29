# ClinicTime — رزنامة مواعيد الطبيب

تطبيق **مستقل تماماً** لطبيب واحد يدير عيادته من هاتفه. لا مرضى يحجزون، لا خادم، لا إنترنت — كل شيء محفوظ على الجهاز.

> هذا التطبيق منفصل عن منصّة `platform_smart_time` المتعددة الأطباء. التوسّع التجاري يبقى هناك؛ هنا نبقيه بسيطاً وأنيقاً.

---

## ما يفعله

| الميزة | التفصيل |
|---|---|
| 📅 رزنامة أنيقة | شريط أيام أفقي (± أسبوع/3 أسابيع) مع عدّاد مواعيد لكل يوم |
| ➕ إضافة موعد | اسم المريض، الهاتف (اختياري)، التاريخ، الوقت، المدة، ملاحظة |
| ⏰ كشف التعارض | تنبيه فوري عند تداخل المواعيد + خيار «متابعة على أي حال» |
| ✅ تمت الزيارة | نافذة لتسجيل المبلغ المستلم (من 0 وأكثر) بالليرة أو الدولار |
| 💬 تذكير واتساب | رسالة عربية جاهزة تُفتح في واتساب قبل الموعد — التوقيت من الإعدادات |
| 📝 تعديل/إلغاء | تعديل كامل أو إلغاء مع بقاء السجل |
| 📊 ملخص مالي | دخل اليوم والشهر وعدد الزيارات، بالعملتين |
| ⚙️ إعدادات | اسم العيادة، اسم الطبيب، العملة الافتراضية، مدة الموعد، توقيت التذكير |

## التشغيل محلياً (PowerShell)

```powershell
cd doctor-calendar
flutter pub get
flutter run -d chrome          # معاينة سريعة في المتصفح
flutter test                   # 6 اختبارات لمنطق التعارض والتسلسل
```

## بناء نسخة الهاتف (PowerShell)

```powershell
cd doctor-calendar
flutter build apk --release --target-platform android-arm64
# الناتج: build\app\outputs\flutter-apk\app-release.apk
```

النسخة المبنية والجاهزة للتثبيت موجودة في `dist\ClinicTime-DoctorCalendar-v1.0.0.apk` (19.4MB، arm64).

## أين تُحفظ البيانات؟

`SharedPreferences` على الجهاز — المفاتيح `ct_*`:

- `ct_appointments` — قائمة المواعيد (JSON)
- `ct_clinic_name`, `ct_doctor_name`, `ct_currency`
- `ct_reminder_default`, `ct_reminder_before`, `ct_default_duration`
- `ct_onboarded`

لا يوجد أي اتصال بشبكة إلا عند فتح واتساب عبر `url_launcher` (رابط محلي `whatsapp://` أو `wa.me`).

## بنية المشروع

```
lib/
├── main.dart                    تشغيل التطبيق + شاشة البداية
├── core/
│   ├── theme.dart               الألوان والخط والأشكال (تيل هوية ClinicTime)
│   └── ar_date.dart             تنسيق التواريخ والأوقات بالعربية
├── models/appointment.dart      نموذج الموعد + منطق conflictsWith
├── services/
│   ├── clinic_store.dart        المخزن (ChangeNotifier + SharedPreferences)
│   └── reminder_service.dart    نص رسالة واتساب + الإطلاق
├── widgets/
│   ├── ui.dart                  SoftCard, StatusChip, EmptyState…
│   ├── date_strip.dart          شريط الأيام
│   └── appointment_tile.dart    بطاقة الموعد
└── screens/
    ├── welcome_screen.dart      إعداد أول مرة
    ├── home_screen.dart         الرزنامة الرئيسية
    ├── appointment_form.dart    إضافة/تعديل + كشف التعارض
    ├── payment_sheet.dart       تمت الزيارة + المبلغ
    ├── patient_details_sheet.dart
    └── settings_screen.dart
```

## كيف يعمل كشف التعارض

موعدان يتعارضان إذا تداخلت فترتاهما:

```
بداية A < نهاية B  &&  بداية B < نهاية A
```

- المواعيد **الملغاة** لا تُحسب.
- عند التعديل يُستثنى الموعد نفسه.
- المعاينة أثناء الكتابة: شارة صفراء داخل النموذج.
- عند الحفظ: نافذة «تعارض في الموعد» بخيار **تغيير الوقت** أو **متابعة على أي حال**.

```dart
bool conflictsWith(Appointment other) {
  if (isCancelled || other.isCancelled || id == other.id) return false;
  final aEnd = start.add(Duration(minutes: durationMinutes));
  final bEnd = other.start.add(Duration(minutes: other.durationMinutes));
  return start.isBefore(bEnd) && other.start.isBefore(aEnd);
}
```

## لقطات

| الترحيب | الرئيسية | التفاصيل |
|---|---|---|
| ![](docs/shots/01-welcome.png) | ![](docs/shots/02-home.png) | ![](docs/shots/03-details.png) |

| النموذج + التذكير | الدفع | التعارض |
|---|---|---|
| ![](docs/shots/04-form.png) | ![](docs/shots/06-payment.png) | ![](docs/shots/07-conflict.png) |

## حدود مقصودة (بساطة)

- طبيب واحد فقط، بلا مزامنة أو حساب سحابي.
- لا يرسل التطبيق رسالة تلقائياً بلا تدخّل: يجهّز الرسالة ويفتح واتساب (واتساب لا يسمح بالإرسال الآلي).
- لا نسخ احتياطي سحابي — البيانات على الجهاز فقط.

## أفكار للمرحلة القادمة (اختيارية)

1. نسخ احتياطي/استيراد JSON من ملف.
2. تصدير تقرير الدخل الشهري PDF.
3. تذكير تلقائي محلي (إشعار) في حال لم يفتح الطبيب واتساب.
4. قائمة مرضى متكررين مع تاريخ الزيارات.
