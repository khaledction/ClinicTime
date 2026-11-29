# 📍 خريطة العمل — أين يوجد كل شيء

> هذا الملف يجيب على سؤال «أين أشغّل؟ وأين الملفات؟» في كل جلسة.

---

## أولاً: مكان العمل (Workspace)

كل العمل الفعلي محفوظ في مجلد واحد اسمه **`doctor-booking-system`** — وهو المستودع (git repo) المنشور على GitHub.

```
doctor-booking-system/                ← المستودع الكامل (هنا يُحفظ كل شيء)
│
├── doctor-calendar/                  ← ★ التطبيق الجديد (رزنامة الطبيب) — هنا كل عملنا
│   ├── lib/                          ← كود التطبيق (Dart)
│   │   ├── main.dart                 ← نقطة التشغيل
│   │   ├── core/                     ← الألوان، الخط، تنسيق التواريخ
│   │   ├── models/                   ← نموذج الموعد + منطق التعارض
│   │   ├── services/                 ← التخزين المحلي + رسالة واتساب
│   │   ├── widgets/                  ← بطاقات وأزرار مشتركة
│   │   └── screens/                  ← الشاشات (رئيسية، نموذج، دفع، إعدادات…)
│   ├── assets/                       ← الخط Cairo + شعار ClinicTime
│   ├── android/ ios/ web/            ← مشاريع المنصّات (لا نعدّل فيها عادة)
│   ├── build/web/                    ← مخرجات بناء الويب (يُخدم في المعاينة)
│   ├── dist/                         ← APK الجاهز للتثبيت
│   ├── docs/shots/                   ← لقطات الشاشة التوثيقية
│   ├── README.md                     ← الدليل الفني
│   └── TRIAL.md                      ← ورقة التجربة
│
├── flutter-app/                      ← تطبيق المنصّة القديم (قبل التحديث الأول) — لا نلمسه
├── license-tool/                     ← أدوات الترخيص (القديم)
├── clinic-app/                       ← صفحة الويب التسويقية (القديم)
├── dist/                             ← مخرجات قديمة (APK المنصّة)
├── RUN.md / PUSH.md / FIRST_UPDATE.md← توثيق المشروع القديم
└── .git/                             ← تاريخ الإصدارات (وسم first-update و second-update)
```

موسيقات مساعدة خارج المستودع:

| المسار | المحتوى |
|---|---|
| `/home/user/backups/` | نسخ احتياطية (tar.gz) لـ first-update و second-update |
| `/home/user/shots/` | لقطات شاشة مؤقتة من الفحص الآلي |
| `/home/user/android-sdk/` | Android SDK (بيئة البناء) |

---

## ثانياً: المعاينة للتجربة (داخل المحادثة) ✅

المعاينة **تعمل الآن** — المنفذ `8090` يخدم `doctor-calendar/build/web`.

- اذهب إلى لوحة **Live Preview** بجانب المحادثة واختر التسمية:
  **«ClinicTime Calendar — معاينة ويب»**
- إن لم تظهر: حدّث الصفحة، أو استخدم الشريط الجانبي للمعاينات.

الرابط المباشر لبيئة التشغيل هذه:

```
https://8090-ikq6s5g6cown4lmmxpllb.e2b.app
```

> هذا الرابط يخص **بيئة العمل الحالية فقط**. لو تغيّرت البيئة، يتغيّر الرابط — عندها اطلب مني «شغّل المعاينة» وأنا أعيد تشغيلها فوراً.

ملاحظة: رابط المنفذ 8080 كان المعاينة القديمة للمنصّة؛ **أوقفتها** لتجنّب الالتباس.

---

## ثالثاً: التشغيل على جهازك (PowerShell)

### أ) تشغيل نسختك المستنسخة (أنت نفّذت الاستنساخ)

```powershell
# اذهب إلى مجلد التطبيق داخل النسخة التي استنسختها
cd path\to\platform_smart_time\doctor-calendar

# مرة واحدة فقط (تنزيل الحزم)
flutter pub get

# المعاينة في المتصفح
flutter run -d chrome
```

عند تشغيل `flutter run -d chrome` سيعلن Flutter عن رابط محلي مثل
`http://localhost:XXXXX` — افتحه في المتصفح إن لم يفتح تلقائياً.

`flutter run` يبقي الطرفية مشغولة. للإيقاف: `q` ثم Enter (أو Ctrl+C).

### ب) تجربة على هاتف موصول بالكابل

```powershell
adb devices
flutter run
```

### ج) تثبيت APK جاهز (بدون بناء — الأسرع)

```powershell
# ملاحظة: APK غير محفوظ في git، حمّله من صفحة الإصدار
Start-Process "https://github.com/khaledction/platform_smart_time/releases/tag/second-update"

# ثم ثبّته على الهاتف
adb install -r "C:\Users\YOU\Downloads\ClinicTime-DoctorCalendar-v1.0.0.apk"
```

أو انقل ملف APK إلى الهاتف وثبّته يدوياً (فعّل «تثبيت من مصادر غير معروفة»).

### د) بناء APK جديد من المصدر

```powershell
cd path\to\platform_smart_time\doctor-calendar
flutter build apk --release --target-platform android-arm64
# الناتج: build\app\outputs\flutter-apk\app-release.apk
```

---

## رابعاً: ماذا يعني «جهازك» و«بيئتي»؟

| | بيئة العمل هنا (Workspace) | جهازك (Windows) |
|---|---|---|
| المحتويات | نفس الملفات + النسخ الاحتياطية + قدرة البناء | نسخة git استنسختها أنت |
| المعاينة | ✅ جاهزة في Live Preview | تحتاج `flutter run -d chrome` |
| البيانات | في ملفات workspace | في Chromium الداخلي لـ Flutter (وليس ملفات) |
| البناء | تم بناؤه هنا (APK 19.4MB) | يمكنك بناءه بنفسك بنفس الأمر |

**مهم:** ما تضيفه من مواعيد في المعاينة **لا ينتقل** إلى هاتفك، والعكس. كل بيئة لها بياناتها (هذا مقصود — التطبيق محلي بالكامل).

---

## خامساً: تحديث نسختك بعد أي تعديل أقوم به

```powershell
cd path\to\platform_smart_time
git pull
cd doctor-calendar
flutter pub get        # فقط إذا تغيّرت الحزم
flutter run -d chrome
```

وحين نصل إلى مرحلة الهاتف، التحديث هو إعادة بناء/تثبيت APK بنفس الأوامر أعلاه.
