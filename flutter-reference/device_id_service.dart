// =====================================================================
// خدمة استخراج معرّف الجهاز (Device ID) — لتطبيق Flutter
// ---------------------------------------------------------------------
// هذا المعرّف هو ما يُرسله الطبيب/العيادة إليك لتوليد كود التفعيل.
// يُستخدم ANDROID_ID على أندرويد و identifierForVendor على iOS.
// ملاحظة: على أندرويد يتغيّر ANDROID_ID إذا تغيّر مفتاح التوقيع
// الخاص بتطبيقك، لذا ثبّت مفتاح التوقيع (keystore) منذ أول إصدار.
// =====================================================================

import 'dart:io';

import 'package:device_info_plus/device_info_plus.dart';

class DeviceIdService {
  static Future<String> getDeviceId() async {
    final info = DeviceInfoPlugin();

    if (Platform.isAndroid) {
      final android = await info.androidInfo;
      // android.id = ANDROID_ID (مستقر لكل جهاز + مفتاح توقيع التطبيق)
      return 'ANDROID-${android.id}';
    }

    if (Platform.isIOS) {
      final ios = await info.iosInfo;
      // identifierForVendor مستقر لكل جهاز + مطوّر التطبيق
      return 'IOS-${ios.identifierForVendor ?? 'unknown'}';
    }

    return 'UNKNOWN-${Platform.operatingSystem}';
  }
}
