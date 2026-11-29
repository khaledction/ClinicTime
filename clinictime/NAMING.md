# 🏷️ قاعدة التسمية الموحّدة

> **مرجع واحد. لا استثناءات. أي اسم جديد يتبع هذا الجدول.**

## الاسم الرسمي للمنتج

**ClinicTime** — رزنامة الطبيب.

## الجدول

| العنصر | الاسم الرسمي | لماذا |
|---|---|---|
| اسم المنتج | **ClinicTime** | الهوية الموحّدة |
| المستودع | `ClinicTime` | اسم واحد على GitHub |
| مجلد git المحلي | `E:\projects\CliniTime\workspace\ClinicTime` | يطابق المستودع |
| **مجلد التطبيق** | **`clinictime`** | ✅ بدل `doctor-calendar` |
| `pubspec.yaml` name | `clinictime` | Dart package |
| Android applicationId | `com.clinictime.app` | معرّف التثبيت |
| Android namespace | `com.clinictime.app` | نفس المعرّف |
| اسم التطبيق على الجهاز | `ClinicTime` | ما يراه الطبيب |
| APK | `ClinicTime-v1.0.0.apk` | بلا لاحقة `DoctorCalendar` |
| حزمة المصدر | `clinictime-source.zip` | بلا `doctor-calendar` |
| عنوان web | `ClinicTime — رزنامة مواعيد الطبيب` | |
| PWA short_name | `ClinicTime` | |

## القاعدة

```
✅ ClinicTime / clinictime / com.clinictime.app
❌ doctor-calendar / doctor_calendar / DoctorCalendar / com.clinictime.doctor_calendar
❌ platform_smart_time / doctor-booking-system
```

## المسار النهائي على جهاز الطبيب

```
E:\projects\CliniTime\
├── workspace\
│   └── ClinicTime\
│       ├── clinictime\          ★ التطبيق
│       ├── flutter-app\         (القديم — مجمّد)
│       └── clinic-app\          (القديم — مجمّد)
├── downloads\
└── backups\
```

## ملاحظات تقنية

- **الاسم على شاشة الهاتف** يُقرأ من `android:label` في `AndroidManifest.xml` وقيمة `CFBundleDisplayName` في iOS — كلاهما `ClinicTime`.
- `applicationId` هو **معرّف التثبيت**: تغييره يعني تطبيقاً جديداً على الجهاز (لن يحدّث القديم). لذلك نضبطه مرة واحدة الآن قبل أي توزيع.
- مجلد `/android/app/src/main/kotlin/com/clinictime/app/` يجب أن يطابق الحزمة في `MainActivity.kt`.
