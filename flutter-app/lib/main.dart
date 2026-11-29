import 'package:clinic_app/core/config.dart';
import 'package:clinic_app/core/constant/app_route.dart';
import 'package:clinic_app/core/licensing/license_service.dart';
import 'package:clinic_app/core/licensing/license_verifier.dart';
import 'package:clinic_app/core/services/storage_service.dart';
import 'package:clinic_app/core/theme/app_theme.dart';
import 'package:clinic_app/router/index.dart';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:get/get.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

SupabaseClient? supabase;

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Get.putAsync(() => StorageService().init());
  await dotenv.load(fileName: ".env");
  try {
    await Supabase.initialize(
      url: Config.supabaseUrlKey,
      anonKey: Config.supabaseAnonKey,
    );
    supabase = Supabase.instance.client;
  } catch (e) {
    // التفعيل يعمل محلياً حتى لو تعذّر الاتصال بقاعدة البيانات
    debugPrint('Supabase init failed: $e');
  }

  // 🔐 بوابة الترخيص: التحقق من التفعيل قبل الدخول إلى التطبيق
  final licenseStatus = await LicenseService.checkStoredLicense();
  final startRoute = licenseStatus == LicenseStatus.valid
      ? AppRoute.splash
      : AppRoute.activation;

  runApp(MyApp(startRoute: startRoute));
}

class MyApp extends StatelessWidget {
  final String startRoute;

  const MyApp({super.key, required this.startRoute});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: Config.appName,
      theme: AppTheme.lightTheme,
      getPages: getPages,
      initialRoute: startRoute,
      // 🌐 العربية + اتجاه RTL
      locale: const Locale('ar'),
      supportedLocales: const [Locale('ar'), Locale('en')],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
    );
  }
}
