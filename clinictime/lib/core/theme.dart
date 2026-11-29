import 'package:flutter/material.dart';

/// هوية ClinicTime — فيروزي هادئ مع لمسات عصرية
class AppColors {
  AppColors._();

  static const Color primary = Color(0xFF0E8B8B);
  static const Color primaryDark = Color(0xFF067070);
  static const Color primaryLight = Color(0xFF22A8A8);
  static const Color mint = Color(0xFFE6F5F4);
  static const Color mintSoft = Color(0xFFF2FAF9);

  static const Color ink = Color(0xFF10282B);
  static const Color inkSoft = Color(0xFF5A7075);
  static const Color hint = Color(0xFF9AAFB3);

  static const Color bg = Color(0xFFF6F9F9);
  static const Color card = Colors.white;
  static const Color line = Color(0xFFE4EEEE);

  static const Color success = Color(0xFF12A67A);
  static const Color successSoft = Color(0xFFE4F7F0);
  static const Color warning = Color(0xFFE09E1A);
  static const Color warningSoft = Color(0xFFFDF5E3);
  static const Color danger = Color(0xFFE15252);
  static const Color dangerSoft = Color(0xFFFDEDED);
  static const Color info = Color(0xFF2E7DD1);
  static const Color infoSoft = Color(0xFFEAF3FC);

  static const LinearGradient heroGradient = LinearGradient(
    colors: [primaryLight, primaryDark],
    begin: Alignment.topRight,
    end: Alignment.bottomLeft,
  );
}

class AppRadius {
  AppRadius._();
  static const double card = 20;
  static const double field = 14;
  static const double pill = 100;
}

class AppShadows {
  AppShadows._();
  static const List<BoxShadow> soft = [
    BoxShadow(color: Color(0x0D0E5B5B), blurRadius: 18, offset: Offset(0, 6)),
  ];
  static const List<BoxShadow> raised = [
    BoxShadow(color: Color(0x1A0E5B5B), blurRadius: 26, offset: Offset(0, 10)),
  ];
}

ThemeData buildTheme() {
  final base = ThemeData.light(useMaterial3: true);
  return base.copyWith(
    scaffoldBackgroundColor: AppColors.bg,
    colorScheme: ColorScheme.fromSeed(
      seedColor: AppColors.primary,
      primary: AppColors.primary,
      surface: AppColors.card,
    ),
    splashFactory: InkSparkle.splashFactory,
    appBarTheme: const AppBarTheme(
      backgroundColor: Colors.transparent,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      centerTitle: false,
      titleTextStyle: TextStyle(
        fontFamily: 'Cairo',
        fontSize: 19,
        fontWeight: FontWeight.w700,
        color: AppColors.ink,
      ),
      iconTheme: IconThemeData(color: AppColors.ink),
    ),
    textTheme: base.textTheme
        .apply(fontFamily: 'Cairo', bodyColor: AppColors.ink)
        .copyWith(
          titleLarge: const TextStyle(
            fontFamily: 'Cairo',
            fontSize: 20,
            fontWeight: FontWeight.w700,
            color: AppColors.ink,
          ),
          titleMedium: const TextStyle(
            fontFamily: 'Cairo',
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: AppColors.ink,
          ),
          bodyMedium: const TextStyle(
            fontFamily: 'Cairo',
            fontSize: 14,
            color: AppColors.ink,
          ),
          bodySmall: const TextStyle(
            fontFamily: 'Cairo',
            fontSize: 12.5,
            color: AppColors.inkSoft,
          ),
        ),
    dividerTheme: const DividerThemeData(
      color: AppColors.line,
      thickness: 1,
      space: 1,
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        elevation: 0,
        minimumSize: const Size.fromHeight(52),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.field),
        ),
        textStyle: const TextStyle(
          fontFamily: 'Cairo',
          fontSize: 15.5,
          fontWeight: FontWeight.w700,
        ),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: AppColors.primaryDark,
        minimumSize: const Size.fromHeight(50),
        side: const BorderSide(color: AppColors.line, width: 1.4),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.field),
        ),
        textStyle: const TextStyle(
          fontFamily: 'Cairo',
          fontSize: 15,
          fontWeight: FontWeight.w600,
        ),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: AppColors.mintSoft,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      hintStyle: const TextStyle(
        fontFamily: 'Cairo',
        color: AppColors.hint,
        fontSize: 14,
      ),
      labelStyle: const TextStyle(
        fontFamily: 'Cairo',
        color: AppColors.inkSoft,
        fontSize: 14,
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppRadius.field),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppRadius.field),
        borderSide: const BorderSide(color: AppColors.line),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppRadius.field),
        borderSide: const BorderSide(color: AppColors.primary, width: 1.8),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppRadius.field),
        borderSide: const BorderSide(color: AppColors.danger),
      ),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: AppColors.card,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.card),
      ),
    ),
    bottomSheetTheme: const BottomSheetThemeData(
      backgroundColor: AppColors.card,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
      ),
    ),
    switchTheme: SwitchThemeData(
      thumbColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.selected)) {
          return AppColors.primary;
        }
        return const Color(0xFFC9D6D6);
      }),
      trackColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.selected)) {
          return AppColors.primary.withAlpha(90);
        }
        return AppColors.line;
      }),
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: AppColors.ink,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      contentTextStyle: const TextStyle(
        fontFamily: 'Cairo',
        fontSize: 13.5,
        color: Colors.white,
      ),
    ),
  );
}
