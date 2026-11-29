# 📤 رفع المشروع إلى المستودع

المستودع **جاهز ومهيّأ** بالفعل (تم عمل أول commit: 351 ملفاً). تحتاج فقط ربطه بمستودعك ودفعه.

---

## 🔴 قبل أي شيء — تحقّق أمني

هذه الملفات **مستثناة تلقائياً** ولا تُرفع (بفضل `.gitignore`):

| الملف | السبب |
|---|---|
| `license-tool/private_key.pem` | 🔒 **مفتاحك التجاري كله** — من يملكه يصنع تراخيص |
| `flutter-app/android/clinic-release.jks` | مفتاح توقيع التطبيق |
| `flutter-app/android/key.properties` | كلمات سر التوقيع |
| `flutter-app/.env` | بيانات اتصال قاعدة البيانات |
| `license-tool/subscriptions.json` / `.csv` | أسماء عملاء وبياناتهم |

> ✅ **تم التحقق:** لا يوجد أي سر في تاريخ المستودع.
> ✅ المفتاح **العام** (`public_key.pem`) يُرفع — وهو آمن وضروري.

---

## الخيار 1: GitHub (الأكثر شيوعاً)

### أ) أنشئ المستودع
1. افتح https://github.com/new
2. **Repository name**: `clinictime` (أو أي اسم)
3. اختر **Private** ✅ (موصى به بشدة — مشروع تجاري)
4. **لا** تضف README أو .gitignore (المشروع يحتوي عليهما)
5. اضغط **Create repository**

### ب) اربط وادفع

```bash
cd doctor-booking-system

# استبدل YOUR-USERNAME باسم حسابك
git remote add origin https://github.com/YOUR-USERNAME/clinictime.git

git branch -M main
git push -u origin main
```

### ج) المصادقة
عند طلب كلمة المرور، استخدم **Personal Access Token** وليس كلمة مرور الحساب:
1. https://github.com/settings/tokens → **Generate new token (classic)**
2. اختر صلاحية `repo`
3. انسخ التوكن (يظهر مرة واحدة) والصقه مكان كلمة المرور

> **أسهل بديل:** استخدم GitHub CLI
> ```bash
> # تثبيت: https://cli.github.com
> gh auth login
> gh repo create clinictime --private --source=. --push
> ```
> الأمر الأخير ينشئ المستودع ويدفع كل شيء بأمر واحد.

---

## الخيار 2: GitLab

```bash
cd doctor-booking-system

# 1) أنشئ مشروعاً فارغاً (Private) على https://gitlab.com/projects/new
# 2) ثم:
git remote add origin https://gitlab.com/YOUR-USERNAME/clinictime.git
git branch -M main
git push -u origin main
```

عند طلب المصادقة، استخدم **Personal Access Token** من:
https://gitlab.com/-/user_settings/personal_access_tokens (صلاحية `write_repository`)

---

## الخيار 3: مستودع خاص على استضافتك

```bash
cd doctor-booking-system
git remote add origin git@your-server.com:user/clinictime.git
git push -u origin main
```
(يتطلب مفتاح SSH مُعدّ على السيرفر)

---

## 🔧 أوامر التحقق بعد الرفع

```bash
# ماذا سيُرفع بالضبط؟
git ls-files | wc -l                  # العدد (المتوقع 351)
git ls-files | grep -iE "private|jks|\.env$|key.properties"   # يجب أن يطبع لا شيء

# حالة الفرع
git status
git log --oneline -1

# عرض الرابط
git remote -v
```

---

## 📝 الرفع التالي (بعد أي تعديل)

```bash
cd doctor-booking-system
git add -A
git commit -m "وصف التعديل"
git push
```

---

## ⚙️ إعدادات موصى بها على GitHub

بعد الرفع، أضف في **Settings → Secrets and variables → Actions** (إن أردت بناءً تلقائياً):
- `SUPABASE_URL`
- `SUPABASE_ANON_KEY`

> وابلغني عندما تنتهي — وسأصمم لك **GitHub Actions** لبناء APK تلقائياً عند كل إصدار.

---

## 🩺 حل المشاكل الشائعة

| المشكلة | الحل |
|---|---|
| `remote origin already exists` | `git remote set-url origin <الرابط>` |
| `Permission denied (publickey)` | استخدم رابط HTTPS بدل SSH |
| `Support for password authentication was removed` | استخدم Personal Access Token (خطوة ج) |
| `failed to push some refs` | `git pull origin main --rebase` ثم `git push` |
| ظهر ملف سرّ بالخطأ في `git status` | `git rm --cached <الملف>` ثم `git commit` — **ولا تدفع قبلها** |
| دُفع سرّ إلى المستودع | أبطِل المفتاح فوراً: `python license_generator.py --gen-keys` وأعد بناء التطبيق بالمفتاح الجديد |
