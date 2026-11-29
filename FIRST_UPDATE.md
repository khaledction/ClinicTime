# 🎯 First Update — نقطة الاستقرار الأولى

> **هذه النقطة محفوظة ومُثبَّتة.** يمكنك دائمًا الرجوع إليها مهما تغيّر المشروع.

---

## 📍 بيانات النقطة

| البند | القيمة |
|---|---|
| **الاسم** | `First Update` |
| **Git tag** | `first-update` |
| **الـ commit** | `e08949b` |
| **الفرع** | `main` |
| **التاريخ** | 2026-11-29 |
| **عدد الملفات** | 352 |

### 🔗 الروابط

- **الإصدار (مع ملفات التحميل):**
  https://github.com/khaledction/platform_smart_time/releases/tag/first-update
- **الشيفرة عند هذه النقطة:**
  https://github.com/khaledction/platform_smart_time/tree/first-update

### 📦 ملفات التحميل المرفقة بالإصدار

| الملف | الحجم | الرابط المباشر |
|---|---|---|
| `clinictime-first-update.apk` | 35.4 MB | [تحميل](https://github.com/khaledction/platform_smart_time/releases/download/first-update/clinictime-first-update.apk) |
| `clinictime-web-preview.tar.gz` | 27.6 MB | [تحميل](https://github.com/khaledction/platform_smart_time/releases/download/first-update/clinictime-web-preview.tar.gz) |

---

## 📋 ما تحتويه هذه النقطة

### التطبيق
- تطبيق Flutter معرّب كاملاً (RTL + خط Cairo) — Android / iOS / Web
- بوابة تفعيل محلية: RSA PKCS#1 v1.5 + SHA-256، **بدون إنترنت**
- ربط الترخيص بمعرّف الجهاز + تاريخ الانتهاء
- حجز مواعيد: أطباء، تخصصات، تقويم، ملف مريض، مواعيدي، إلغاء
- وضع بيانات محلية تلقائي عند غياب قاعدة البيانات (6 أطباء + 6 تخصصات)
- هوية ClinicTime: لوغو مخصص + فيروزي `#0E8B8B`

### أداة التوليد
- إصدار تراخيص، تجديد، سجل مشتركين، تصدير CSV
- ترخيص تجريبي جاهز (`DEMO-DEVICE-001`)

### الاختبارات
- 6/6 اختبارات Dart
- 5/5 اختبارات JavaScript
- APK موقّع ومختبَر

---

## 🔄 كيف تعود إلى هذه النقطة؟

### 1) عرض الملفات فقط (بدون تغيير مشروعك)
افتح الرابط في المتصفح:
```
https://github.com/khaledction/platform_smart_time/tree/first-update
```

### 2) استخراج نسخة كاملة للعمل عليها
```powershell
# في PowerShell
git clone --branch first-update https://github.com/khaledction/platform_smart_time.git clinictime-v1
cd clinictime-v1
```

### 3) العودة مؤقتاً داخل مشروعك الحالي (للمقارنة)
```powershell
cd doctor-booking-system

git stash                    # احفظ تعديلاتك غير الملتزمة
git checkout first-update    # اذهب إلى نقطة الاستقرار
# ... اعمل ما تشاء، أو انسخ ملفاً منها ...
git checkout main            # عد إلى عملك
git stash pop                # استرجع تعديلاتك
```

### 4) مقارنة ما تغيّر منذ هذه النقطة
```powershell
git diff first-update..main --stat        # ملخص الملفات المتغيرة
git diff first-update..main -- lib/       # تفاصيل مجلد معين
```

### 5) إنكار كل ما بعد هذه النقطة (**خطير — يفقد العمل اللاحق**)
```powershell
git checkout main
git reset --hard first-update
git push --force origin main
```
> ⚠️ لا تفعل هذا إلا إذا كنت متأكداً. الأفضل: أنشئ فرعاً جديداً للمحاولة:
> ```powershell
> git checkout -b experiment first-update
> ```

---

## 🏗️ استراتيجية العمل المقترحة بعد هذه النقطة

بما أنك ستغيّر **جوهر المشروع**، أنصح بـ:

### الفرع الرئيسي `main` = نسخة مستقرة دائماً
```powershell
# ابدأ من نقطة الاستقرار
git checkout first-update
git checkout -b v2-core            # فرع للتغييرات الجوهرية
```
اعمل في `v2-core`، وعندما تصل لنتيجة مرضية:
```powershell
git checkout main
git merge v2-core
git tag -a "second-update" -m "التحديث الثاني"
git push origin main --tags
```

### أسماء إصدارات موصى بها
| الاسم | متى |
|---|---|
| `first-update` ✅ | الآن — الأساس |
| `second-update` | إعادة بناء الجوهر |
| `third-update` | إضافة أنظمة جديدة |

**قاعدة سريعة:** بعد كل خطوة كبيرة وناجحة → tag جديد. هكذا لا تفقد شيئاً أبداً.

---

## 💾 نسخ احتياطية

### النسخة الكاملة (تشمل المفاتيح — ليست على GitHub)
```
/home/user/backups/clinictime-first-update-20261129.tar.gz   (71 MB)
```
تحتوي: الشيفرة + **المفتاح الخاص** + **keystore** + `.env` + `.dart_tool` (مخرجات بناء).

> 🔴 **هذه النسخة تحتوي أسرارك.** خزّنها في مدير كلمات مرور أو قرص مشفّر.
> احفظها خارج GitHub — فالمستودع لا يحتوي المفتاح الخاص ولا الـ keystore.

### ماذا يجب أن تحفظه في مكان منفصل؟
| الملف | لماذا |
|---|---|
| `license-tool/private_key.pem` | مفتاحك التجاري — بدونه لا تصدر تراخيص |
| `flutter-app/android/clinic-release.jks` | توقيع التطبيق — تغييره يبطل تراخيص العملاء |
| `flutter-app/android/key.properties` | كلمات سر التوقيع |
| `flutter-app/.env` | بيانات اتصال قاعدة البيانات |

**نصيحة:** ارفع هذه الأربعة (بعد ضغطها في ملف واحد محمي بكلمة مرور) إلى Google Drive / OneDrive — مكان خاص بك، لا مستودع عام.

---

## ❓ سؤالك: هل تنشئ مستودعاً جديداً؟

**لا حاجة.** الأسباب:

| الضرورة | الحل الأفضل |
|---|---|
| الرجوع لنسخة سابقة | ✅ Git tags (هذا الملف) |
| تجربة تغيير جوهري بجرأة | ✅ فرع منفصل (`git checkout -b`) |
| مشروع منتج مختلف تماماً (اسم/علامة أخرى) | 🆕 مستودع جديد |
| إعطاء نسخة لعميل/مطوّر آخر | 🆕 مستودع منفصل أو Fork |

**متى تنشئ مستودعاً جديداً فعلاً؟**
- إذا كان المشروع الجديد **منتجاً مستقلاً** بعلامة تجارية مختلفة
- إذا أردت بيع نسخة كود لجهة أخرى وقفل تاريخها

**غير ذلك:** الفرع + الـ tag أنظف وأسهل بكثير من إدارة مستودعين.

> **ملاحظة:** المستودع الحالي **Public**. إن كان المشروع تجارياً، حوّله لـ Private:
> Settings → General → Change visibility → Private

---

## 🔔 إن حدث خطأ

```powershell
# 1) اعرف أين أنت
git status
git log --oneline -5

# 2) ألغِ آخر commit (مع الاحتفاظ بالتعديلات)
git reset --soft HEAD~1

# 3) ألغِ التعديلات غير الملتزمة
git checkout -- .

# 4) ارجع تماماً إلى نقطة الاستقرار
git checkout first-update

# 5) لسؤال "أين كانت هذه النقطة؟"
git show first-update --stat
```

**قاعدة ذهبية:** قبل أي تغيير كبير:
```powershell
git tag -a "before-big-change" -m "قبل التغيير الكبير"
git push origin before-big-change
```
