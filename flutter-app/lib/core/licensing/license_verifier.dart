// =====================================================================
// التحقق من ترخيص التفعيل محلياً — RSA PKCS#1 v1.5 + SHA-256
// ---------------------------------------------------------------------
// يتحقق من: صيغة الكود → التوقيع الرقمي → مطابقة معرّف الجهاز →
// تاريخ الانتهاء. كل ذلك دون اتصال بالإنترنت.
//
// المفتاح العام مضمّن بصيغة JWK (n, e) — يُولَّد بأداة Python:
//   python license_generator.py --gen-keys
// =====================================================================

import 'dart:convert';
import 'dart:typed_data';

import 'package:pointycastle/export.dart';

enum LicenseStatus {
  valid,
  invalidFormat,
  invalidSignature,
  wrongDevice,
  expired,
}

class LicenseVerifier {
  // 🔑 المفتاح العام (JWK) — من مخرجات أداة Python
  static const String _jwkN =
      'nzCfFQXPg4yC9Xa2MzkGRuSWAZ_vMgLDW-wIywdBGB8BmCGfp1U8e1tmvT8J3v4nwjer7Fah4o_xZfIhzpJA0CMKUbrlFrgbXTg_RF2XWasOltXZcwAX2tf2RRdUPZknFkTkxP0J8FTtKrY-7E_mZRgUTMvDgs4vfoDr6JEEsqltrCqUTuWvsU1G94Tbez41QPF1fyH-X3qQXcgWNJh2lV0zm2y2rw9EooWKftujMxBNT_B_zC3ow5ALrf7VGRbRgnV8cMoBQyjUHSYSstQDKOycv34Z1YOA0yqSx-2y9_IQWDEyZfP7BiW6_Xn4zSBlLwnU5bz5faz6O1DWnPRKMw';
  static const String _jwkE = 'AQAB'; // 65537

  static LicenseStatus verify(String code, String deviceId) {
    final parts = code.trim().split('.');
    if (parts.length != 2) return LicenseStatus.invalidFormat;

    final Uint8List payloadBytes;
    final Uint8List signatureBytes;
    final Map<String, dynamic> payload;
    try {
      payloadBytes = _b64urlDecode(parts[0]);
      signatureBytes = _b64urlDecode(parts[1]);
      payload = jsonDecode(utf8.decode(payloadBytes)) as Map<String, dynamic>;
    } catch (_) {
      return LicenseStatus.invalidFormat;
    }

    // 1) التحقق من التوقيع الرقمي أولاً (RSA + SHA-256)
    //    — يُتحقق منه قبل قراءة الحقول حتى لا يُعتمد على بيانات غير موثوقة
    if (!_verifySignature(payloadBytes, signatureBytes)) {
      return LicenseStatus.invalidSignature;
    }

    // 2) مطابقة معرّف الجهاز
    if (payload['device_id'] != deviceId) return LicenseStatus.wrongDevice;

    // 3) تاريخ الانتهاء (حتى نهاية يوم الانتهاء)
    final expiry = DateTime.tryParse(payload['expiry']?.toString() ?? '');
    if (expiry == null) return LicenseStatus.invalidFormat;
    final endOfDay = DateTime(expiry.year, expiry.month, expiry.day, 23, 59, 59);
    if (DateTime.now().isAfter(endOfDay)) return LicenseStatus.expired;

    return LicenseStatus.valid;
  }

  static bool _verifySignature(Uint8List data, Uint8List signature) {
    try {
      final publicKey = RSAPublicKey(
        _bytesToBigInt(_b64urlDecode(_jwkN)),
        _bytesToBigInt(_b64urlDecode(_jwkE)),
      );
      final signer = RSASigner(SHA256Digest(), '0609608648016503040201');
      signer.init(false, PublicKeyParameter<RSAPublicKey>(publicKey));
      return signer.verifySignature(data, RSASignature(signature));
    } catch (_) {
      return false;
    }
  }

  static Uint8List _b64urlDecode(String input) {
    var s = input.replaceAll('-', '+').replaceAll('_', '/');
    while (s.length % 4 != 0) {
      s += '=';
    }
    return base64.decode(s);
  }

  static BigInt _bytesToBigInt(Uint8List bytes) {
    var result = BigInt.zero;
    for (final b in bytes) {
      result = (result << 8) + BigInt.from(b);
    }
    return result;
  }
}
