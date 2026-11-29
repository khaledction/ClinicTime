# 🔧 خطأ `activeThumbColor` — الحل والأوامر

## ما حدث

```
lib/screens/appointment_form.dart:528: Error: No named parameter with the name 'activeThumbColor'
lib/screens/settings_screen.dart:317: Error: No named parameter with the name 'activeThumbColor'
```

`activeThumbColor` **أُضيف في Flutter 3.35**. نسختك 3.32 لا تعرفه — تستخدم `activeColor` عوضاً عنه.

> ملاحظة: `flutter analyze` عندك **لم يكشفه** لأنه لا يعرف إصدار SDK الحقيقي؛ الخطأ ظهر عند الترجمة الفعلية (`flutter run`).
> لهذا أعدت توليد الحزمة بعد **بناء ويب كامل** — أقوى فحص ممكن.

---

## ✅ الحزمة الجديدة جاهزة (v2)

**اسم الملف:** `clinictime-compat.zip` (1.5 MB) — من لوحة **Files** بجانب المحادثة.

### ما تغيّر عن v1

| التغيير |
|---|
| ✅ `activeThumbColor` محذوف من الملفين |
| ✅ `SwitchThemeData` صريح في `theme.dart` (لون موحّد: تيل عند التفعيل، رمادي عند الإيقاف) |
| ✅ إعادة توليد `.dart_tool` (كان تالفاً وسبّب 1611 خطأ) |

### التحقق الذي أجريته

| الفحص | النتيجة |
|---|---|
| `flutter pub get` | ✅ |
| `flutter analyze` | ✅ No issues found |
| `flutter test` | ✅ **10/10** |
| `flutter build web` | ✅ **ترجمة كاملة ناجحة** ← هذا ما يكشف أخطاء مثل `activeThumbColor` |

---

## الأوامر (الصق كاملاً)

```powershell
cd E:\projects\CliniTime
Remove-Item -Recurse -Force .\workspace\ClinicTime -ErrorAction SilentlyContinue

Expand-Archive -Path "$env:USERPROFILE\Downloads\clinictime-compat.zip" `
               -DestinationPath "E:\projects\CliniTime\workspace\ClinicTime\clinictime" -Force

cd E:\projects\CliniTime\workspace\ClinicTime\clinictime
Test-Path pubspec.yaml     # True

flutter pub get
flutter run -d chrome
```

> ⚠️ **تأكد أنك نزّلت `clinictime-compat.zip` مرة أخرى** — النسخة القديمة على جهازك فيها الخطأ نفسه.

### إن كنت لا تزال في المشروع القديم

احذف `pubspec.lock` الذي وُلّد على نسختك السابقة؟ لا حاجة — الحزمة الجديدة بلا lock، و `Expand-Archive -Force` سيستبدل الملفات.

---

## إن أردت الإصلاح اليدوي بدل تنزيل الحزمة

في ملفين فقط، احذف السطر:

```dart
activeThumbColor: AppColors.primary,
```

- `lib\screens\appointment_form.dart` (السطر ~528)
- `lib\screens\settings_screen.dart` (السطر ~317)

ثم أضف في `lib\core\theme.dart` قبل `snackBarTheme`:

```dart
switchTheme: SwitchThemeData(
  thumbColor: WidgetStateProperty.resolveWith((states) =>
      states.contains(WidgetState.selected)
          ? AppColors.primary
          : const Color(0xFFC9D6D6)),
  trackColor: WidgetStateProperty.resolveWith((states) =>
      states.contains(WidgetState.selected)
          ? AppColors.primary.withAlpha(90)
          : AppColors.line),
),
```

ثم:
```powershell
flutter clean
flutter pub get
flutter run -d chrome
```

---

## ملاحظة على `flutter analyze`

عندك أعطى «No issues found» ثم فشلت الترجمة. السبب: التحليل يستخدم SDK التحليل فقط، بينما `flutter run` يستخدم **مترجم Dart الفعلي** الذي يتحقق من التوقيعات.

**القاعدة:** قبل أي نشر، شغّل `flutter build web` أو `flutter run` — لا تكتفِ بـ `analyze`.

---

## بديل: تخطَّ Flutter كلياً

| الخيار | الوقت |
|---|---|
| **APK على الهاتف** — `ClinicTime-v1.1.0.apk` | دقيقة |
| **معاينة الويب** في Live Preview | فوري |
| تشغيل محلي عبر Flutter | 10–20 دقيقة (بناء أول مرة) |
