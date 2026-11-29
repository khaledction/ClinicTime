# 🔐 أداة توليد التراخيص — دليل الاستخدام

أداة سطر أوامر (Python) تملكها أنت فقط كمزوّد. توقّع أكواد التفعيل بالمفتاح الخاص (RSA 2048).

## التثبيت

```bash
pip install -r requirements.txt
```

## الأوامر

### 1) توليد مفاتيح جديدة (مرة واحدة فقط، قبل البيع)

```bash
python license_generator.py --gen-keys
```

يطبع المفتاح العام بصيغة JWK — انسخه إلى:
- `flutter-app/lib/core/licensing/license_verifier.dart` → حقل `_jwkN`
- `clinic-app/index.html` → (اختياري، للنسخة الويب)

> ⚠️ **احتفظ بـ `private_key.pem` كما تحتفظ بمفتاح الخزنة.** من يملكه يصنع تراخيص.

### 2) تسجيل عيادة جديدة (الطريقة المعتادة)

```bash
python license_generator.py --register --device-id "ANDROID-9f2c1a" --clinic "عيادة النور" --months 12
```

- يطلب منك الطبيب **Device ID** الظاهر في شاشة التفعيل (مثل `ANDROID-9f2c1a`).
- الأداة تحسب تاريخ الانتهاء (12 شهراً من اليوم) + توقّع الكود + تحفظ السجل.
- أرسل الكود للعيادة → تلصقه في التطبيق → يعمل.

خيارات إضافية: `--plan "سنوي"`، أو تاريخ صريح `--expiry 2027-12-31` بدل `--months`.

### 3) إصدار كود سريع بدون حفظ في السجل

```bash
python license_generator.py --license --device-id "ANDROID-xxx" --expiry 2027-12-31
```

### 4) عرض كل المشتركين وحالتهم

```bash
python license_generator.py --list
```

```
العيادة           الجهاز          الانتهاء    الأيام  الحالة
عيادة النور        ANDROID-9f2c1a  2028-11-28  730    🟢 نشط
مركز الشفاء        ANDROID-77bd3e  2027-05-31  183    🟢 نشط
عيادة الأمل        ANDROID-1a2b3c  2026-12-15  17     🟡 قريب الانتهاء
```

### 5) تجديد اشتراك

```bash
python license_generator.py --renew "عيادة النور" --months 12
```

يقبل اسم العيادة أو معرّف الجهاز. التجديد يبدأ من تاريخ الانتهاء الحالي إن كان مستقبلاً.

### 6) التحقق من أي كود

```bash
python license_generator.py --verify "eyJkZXZpY2VfaWQiOi..."
```

يفحص التوقيع + يطبع المحتوى + يحسب الأيام المتبقية.

### 7) تصدير السجل إلى Excel/CSV

```bash
python license_generator.py --export-csv
```

→ `subscriptions.csv` (بترميز UTF-8 يدعم العربية في Excel).

### 8) ترخيص تجريبي (للتطوير)

```bash
python license_generator.py --demo
```

→ يحفظ `demo_license.txt` صالحاً سنة لجهاز `DEMO-DEVICE-001`.

## ملفات الأداة

| الملف | الوصف |
|---|---|
| `license_generator.py` | الأداة |
| `private_key.pem` | 🔒 مفتاحك الخاص — سري |
| `public_key.pem` | 🔓 يُضمَّن في التطبيق |
| `subscriptions.json` | سجل المشتركين (يُنشأ تلقائياً) |
| `subscriptions.csv` | تصدير السجل |
| `demo_license.txt` | الترخيص التجريبي |
| `test_verify.js` | اختبارات خوارزمية التحقق في JS |

## أسئلة متكررة

**تغيّر Device ID للعميل؟** إذا أعاد تثبيت التطبيق على أندرويد سيحصل على نفس ANDROID_ID عادة، لكن تغيير الجهاز أو مفتاح التوقيع يغيّره. في هذه الحالة: أصدر ترخيصاً جديداً على المعرّف الجديد.

**العميل يشتكي "انتهت الصلاحية"؟** شغّل `--list` لترى الانتهاء، ثم `--renew` وأرسل الكود الجديد.

**هل يعمل الكود دون إنترنت؟** نعم — التحقق محلي بالكامل (توقيع RSA + تاريخ + معرّف الجهاز).
