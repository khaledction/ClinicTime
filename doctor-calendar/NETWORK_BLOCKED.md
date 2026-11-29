# 🚫 الشبكة عندك لا تصل إلى github.com — هذا هو كل الخطأ

## ماذا تقول الرسالة؟

```
curl: (6) Could not resolve host: github.com
```

هذا **ليس** خطأ في الأوامر ولا في التطبيق. معناه: **جهازك لا يستطيع ترجمة اسم github.com إلى عنوان IP** — أي أن شبكتك تحجب github.com (شائع جداً في بعض الدول والشبكات).

بينما **pub.dev و Flutter يعملان عندك** (رأينا أمس `Got dependencies` و`flutter tool` اشتغلا) — أي أن الحجب على github.com تحديداً.

---

## 🎯 الحل الأول: لا تحتاج GitHub إطلاقاً — التطبيق في لوحة الملفات في المحادثة

**ملفان جاهزان الآن للمعاينة والتنزيل من هذه المحادثة مباشرة:**

| الملف | الحجم | الاستخدام |
|---|---|---|
| `doctor-calendar.zip` | 2.5 MB | كود المشروع للتشغيل على حاسوبك |
| `ClinicTime-DoctorCalendar-v1.0.0.apk` | 19 MB | التطبيق الجاهز للهاتف |

اضغط أي منهما في **لوحة الملفات (Files)** بجانب المحادثة ← تحميل. لا شبكة، لا GitHub، لا أوامر.

---

## ⚠️ لاحظ أيضاً: PATH اختفى لأنه نافذة جديدة

في نهاية سجلك:

```
flutter : The term 'flutter' is not recognized
```

هذا لأنك فتحت **نافذة PowerShell جديدة** ولم تضف Flutter إلى PATH الدائم بعد (عملت في الجلسة القديمة فقط). الحل دائم:

```powershell
[Environment]::SetEnvironmentVariable("Path", $env:Path + ";E:\dev\flutter\bin", "User")
```

ثم **أغلق النافذة وافتحها**، وتأكّد:

```powershell
where.exe flutter
```

أو استخدم المسار الكامل في كل مرة بدون PATH:

```powershell
E:\dev\flutter\bin\flutter.bat --version
```

---

## 📋 تشخيص سريع لشبكتك (اختياري)

انسخ هذا في PowerShell لتعرف **أي المضيفات محجوبة** وأيها يعمل:

```powershell
"=== DNS ==="
Resolve-DnsName github.com -ErrorAction SilentlyContinue | Select-Object -First 2
Resolve-DnsName pub.dev -ErrorAction SilentlyContinue | Select-Object -First 2

"=== HTTPS ==="
foreach ($u in @(
  "https://api.github.com",
  "https://pub.dev",
  "https://storage.googleapis.com/flutter_infra_release/releases/releases_windows.json"
)) {
  try {
    $r = Invoke-WebRequest -Uri $u -UseBasicParsing -TimeoutSec 15
    Write-Host "OK   $u  (HTTP $($r.StatusCode))"
  } catch {
    Write-Host "FAIL $u  — $($_.Exception.Message)"
  }
}

"=== Proxy ==="
netsh winhttp show proxy
```

**كيف تقرأ النتيجة:**
- `storage.googleapis.com` يعمل؟ ← يمكنك إكمال تثبيت Flutter فقط.
- `pub.dev` يعمل و`github.com` لا؟ ← عندك حجب على GitHub فقط. استخدم الملفات أعلاه.
- لا شيء يعمل؟ ← الشبكة مقطوعة كلياً، استخدم بيانات الهاتف (Hotspot) للتجربة مرة.

---

## إن أردت GitHub رغم الحجب — VPN

شغّل VPN أو أي نفق آمن، ثم:

```powershell
curl.exe -L --retry 3 -o "$env:TEMP\doctor-calendar.zip" "https://github.com/khaledction/platform_smart_time/releases/download/second-update/doctor-calendar-source.zip"
```

---

## الملخص العملي

1. **ملفا ZIP و APK موجودان في لوحة الملفات في المحادثة** ← لا تحتاج GitHub أصلاً.
2. **لجعل Flutter دائماً متاحاً**: أضف PATH بحسابك (User) كما في الأعلى.
3. **للحكم على التطبيق**: استخدم **المعاينة في Live Preview** — تعمل الآن بجانبك.
4. **للهاتف**: نزّل `ClinicTime-DoctorCalendar-v1.0.0.apk` من لوحة الملفات وثبّته.
