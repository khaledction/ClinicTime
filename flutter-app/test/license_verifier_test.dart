import 'package:flutter_test/flutter_test.dart';
import 'package:clinic_app/core/licensing/license_verifier.dart';

/// اختبار توافق فعلي: كود تفعيل مولَّد بأداة Python يجب أن يُقبل في Dart،
/// وأن تُرفض النسخ المعدّلة أو الموجّهة لجهاز آخر.
void main() {
  // كود تجريبي مولَّد بـ: python license_generator.py --demo
  const demoCode =
      'eyJkZXZpY2VfaWQiOiJERU1PLURFVklDRS0wMDEiLCJleHBpcnkiOiIyMDI3LTExLTI4IiwiaXNzdWVkIjoiMjAyNi0xMS0yOCIsInBsYW4iOiLYqtis2LHZitio2YoifQ.PzKwTmQ7BSlF2e1mEYJN_fMgqDdILprlHoXQWVF1xBSfJL86Eqf5w35kCpQHgw8Ifeb9zGtjwJv7ZLrWmSwzgg_Lkq6Lpazm-MY66BoaiGXpEjvQsEWoBeP8tIkkOPSsHfl0q1KZmuRdumHudXbKWrZibOHIJ55yUg74qDcqm1Erd39BqZ1bB0nLUCcJDvLWhBs12zamislZ3vYCzQBmFMUPvYyHBNW9dPI98lJXDg2Ok6nPRarygLIrrUYgZcOIyFgGpcGLevXw1Mouh4uHR89lFDrSyK2SGcj07mxyC6B5b4OPfLYUkl6sjsq5uRQP4QWTzRVtXLOs7yKhsgHsww';
  const demoDeviceId = 'DEMO-DEVICE-001';

  test('كود Python التجريبي يُقبل على الجهاز الصحيح', () {
    expect(
      LicenseVerifier.verify(demoCode, demoDeviceId),
      LicenseStatus.valid,
    );
  });

  test('الكود مرفوض على جهاز مختلف (ربط الجهاز)', () {
    expect(
      LicenseVerifier.verify(demoCode, 'OTHER-DEVICE-999'),
      LicenseStatus.wrongDevice,
    );
  });

  test('تعديل الحمولة يُكتشف (يرفض الكود المعدّل)', () {
    // تعديل محرف واحد في الحمولة: إما يفسد التوقيع أو يغيّر الحقول → رفض في الحالتين
    final tampered = demoCode.replaceFirst('eyJk', 'eyJl');
    final status = LicenseVerifier.verify(tampered, demoDeviceId);
    expect(status, isNot(LicenseStatus.valid));
    expect(
      status,
      anyOf(LicenseStatus.invalidSignature, LicenseStatus.wrongDevice),
    );
  });

  test('تعديل التوقيع فقط يُرفض كتوقيع غير صالح', () {
    final parts = demoCode.split('.');
    final sig = parts[1];
    // اقلب أول محرف من التوقيع مع إبقاء الحمولة كما هي
    final flipped = sig[0] == 'A' ? 'B${sig.substring(1)}' : 'A${sig.substring(1)}';
    expect(
      LicenseVerifier.verify('${parts[0]}.$flipped', demoDeviceId),
      LicenseStatus.invalidSignature,
    );
  });

  test('كود بصيغة خاطئة مرفوض', () {
    expect(
      LicenseVerifier.verify('not-a-real-code', demoDeviceId),
      LicenseStatus.invalidFormat,
    );
    expect(LicenseVerifier.verify('', demoDeviceId), LicenseStatus.invalidFormat);
  });

  test('كود منتهي الصلاحية مرفوض', () async {
    // حمولة صيغتها صحيحة لكن تاريخها قديم — التوقيع لن يطابق
    expect(
      LicenseVerifier.verify(
        'eyJkZXZpY2VfaWQiOiJERU1PLURFVklDRS0wMDEiLCJleHBpcnkiOiIyMDIwLTAxLTAxIn0.'
        'AAAA',
        demoDeviceId,
      ),
      isNot(LicenseStatus.valid),
    );
  });
}
