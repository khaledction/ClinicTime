// =====================================================================
// خدمة الترخيص — حفظ الكود والتحقق منه عند إقلاع التطبيق
// =====================================================================

import 'package:shared_preferences/shared_preferences.dart';

import 'device_id_service.dart';
import 'license_verifier.dart';

class LicenseService {
  static const String _licenseKey = 'clinic_license_code';

  static Future<String> getDeviceId() => DeviceIdService.getDeviceId();

  /// التحقق من الترخيص المخزّن على الجهاز (يُستدعى عند إقلاع التطبيق)
  static Future<LicenseStatus> checkStoredLicense() async {
    final prefs = await SharedPreferences.getInstance();
    final code = prefs.getString(_licenseKey);
    if (code == null || code.isEmpty) return LicenseStatus.invalidFormat;
    final deviceId = await DeviceIdService.getDeviceId();
    return LicenseVerifier.verify(code, deviceId);
  }

  static Future<void> saveLicense(String code) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_licenseKey, code.trim());
  }

  static Future<void> clearLicense() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_licenseKey);
  }
}
