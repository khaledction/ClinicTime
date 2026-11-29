// =====================================================================
// خدمة استخراج معرّف الجهاز (Device ID)
// ---------------------------------------------------------------------
// هذا المعرّف هو ما يُرسله الطبيب/العيادة للمزوّد لتوليد كود التفعيل.
// ANDROID_ID على أندرويد، و identifierForVendor على iOS،
// ومعرّف عشوائي ثابت محفوظ محلياً على الويب (للتجربة في المتصفح).
// ⚠️ ثبّت مفتاح توقيع التطبيق (keystore) منذ أول إصدار — على أندرويد
// يتغيّر ANDROID_ID إذا تغيّر مفتاح التوقيع، ما سيبطل تراخيص العملاء.
// =====================================================================

import 'dart:io' show Platform;
import 'dart:math';

import 'package:device_info_plus/device_info_plus.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:shared_preferences/shared_preferences.dart';

class DeviceIdService {
  static const String _webIdKey = 'clinic_web_device_id';

  static Future<String> getDeviceId() async {
    // 🌐 الويب: معرّف عشوائي ثابت يُحفظ في المتصفح (للتجربة فقط)
    if (kIsWeb) {
      final prefs = await SharedPreferences.getInstance();
      var id = prefs.getString(_webIdKey);
      if (id == null || id.isEmpty) {
        final rnd = Random.secure();
        final part = List.generate(10, (_) => rnd.nextInt(36))
            .map((n) => n.toRadixString(36))
            .join()
            .toUpperCase();
        id = 'WEB-$part';
        await prefs.setString(_webIdKey, id);
      }
      return id;
    }

    final info = DeviceInfoPlugin();

    if (Platform.isAndroid) {
      final android = await info.androidInfo;
      return 'ANDROID-${android.id}';
    }

    if (Platform.isIOS) {
      final ios = await info.iosInfo;
      return 'IOS-${ios.identifierForVendor ?? 'unknown'}';
    }

    return 'UNKNOWN-${Platform.operatingSystem}';
  }
}
