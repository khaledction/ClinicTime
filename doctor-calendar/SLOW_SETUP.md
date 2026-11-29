# ⏳ «flutter pub get» يتأخر — متى يكون طبيعياً ومتى يكون عالقاً؟

## الحقيقة: في المرة الأولى **طبيعي**

عدد الحزم المطلوبة: **54 حزمة** (معتمَدة في `pubspec.lock`). في المرة الأولى ينزّلها Flutter جميعاً من pub.dev.

| السيناريو | المدة المتوقعة |
|---|---|
| أول `pub get` (شبكة جيدة) | 30 ثانية – دقيقتان |
| أول `pub get` (شبكة بطيئة/محجوبة جزئيًا) | 3 – 10 دقائق |
| أي `pub get` لاحق (من الكاش) | 1 – 5 ثوانٍ |

> عندي في بيئة البناء: 1.2 ثانية — لأن الكاش ممتلئ. عندك الكاش فارغ.

---

## كيف تعرف أنه يعمل وليس عالقاً؟

**اطلب التفاصيل** — الأمر يتكلم بما يفعله:

```powershell
flutter pub get -v
```

أو إن كان عالقاً من غير مخرجات:

```powershell
flutter pub get --verbose 2>&1 | Tee-Object -FilePath pub_get_log.txt
```

راقب السطر الأخير:
- `Resolving dependencies...` ← يعمل (يبحث عن إصدارات متوافقة)
- `Downloading xxx...` ← يعمل (ينزّل)
- `Got dependencies!` ← **انتهى بنجاح** ✅

---

## القاعدة العملية

1. **انتظر 5 دقائق كاملة** دون ضغط أزرار ودون أسهم في الطرفية — الضغط على المفاتيح يُظهر رموزاً تُربك المخرجات.
2. إن بقي ساكناً أكثر من 10 دقائق: اضغط **Ctrl + C** ثم أعد الأمر:

```powershell
flutter pub get
```

إعادة المحاولة **تكمل** مما نُزّل (Flutter يحتفظ بما حمّله في `%LOCALAPPDATA%\Pub\Cache`).

---

## إن تكرر التعليق — اضبط شبكة بديلة

### أ) المرايا (شائعة الاستخدام وتعمل مع Flutter)

```powershell
$env:PUB_HOSTED_URL = "https://pub.flutter-io.cn"
$env:FLUTTER_STORAGE_BASE_URL = "https://storage.flutter-io.cn"
flutter pub get
```

هذه المتغيرات تسري على الجلسة الحالية. لجعلها دائمة:

```powershell
[Environment]::SetEnvironmentVariable("PUB_HOSTED_URL", "https://pub.flutter-io.cn", "User")
[Environment]::SetEnvironmentVariable("FLUTTER_STORAGE_BASE_URL", "https://storage.flutter-io.cn", "User")
```

> ملاحظة: هذه المرايا غير رسمية. لو لم تعمل، استخدم VPN أو نقطة اتصال من الهاتف.

### ب) نقطة اتصال الهاتف (Hotspot) — الأسرع للحزم

بعض الشبكات تحجب pub.dev. جرّب من شبكة الهاتف لبضع دقائق فقط لإتمام التنزيل، ثم عد لشبكتك.

---

## بعد انتهاء pub get

```powershell
flutter run -d chrome
```

**إن ظهر:** `No devices found` أو تعليق في البناء — استخدم وضع خادم الويب:

```powershell
flutter run -d web-server --web-port=8081 --web-hostname=127.0.0.1
```

ثم افتح `http://127.0.0.1:8081` في المتصفح.

> أول `flutter run` أيضاً بطيء (3–8 دقائق): Flutter يُنزّل حزم الويب ويجمعها. المرة الثانية تصبح ثوانٍ.

---

## تذكير: لا تحتاج هذا كله للحكم على التطبيق

- **المعاينة** في Live Preview تعمل الآن — صفر إعداد.
- **APK** في لوحة الملفات (`ClinicTime-DoctorCalendar-v1.0.0.apk`) — ثبّته على الهاتف مباشرة.
- الـ `pub get` لا يلزم إلا إن أردت **تعديل الكود بنفسك**.
