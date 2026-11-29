import 'package:flutter/foundation.dart';
import 'package:url_launcher/url_launcher.dart';

import '../core/ar_date.dart';
import '../models/appointment.dart';

/// إرسال تذكير للمريض عبر واتساب + تجهيز رسالة جاهزة
class ReminderService {
  ReminderService._();

  static const _currencyLabels = {'SYP': 'ل.س', 'USD': r'$'};

  static String currencyLabel(String code) =>
      _currencyLabels[code] ?? code;

  /// صياغة رسالة التذكير — لطيفة وواضحة
  static String buildMessage({
    required Appointment appointment,
    required String clinicName,
    required String doctorName,
    String? clinicAddress,
    String? clinicPhone,
    String? footerNote,
    int minutesBefore = 0,
  }) {
    final b = StringBuffer();
    b.writeln('مرحباً ${appointment.patientName} 🌿');
    b.writeln();
    b.writeln('نذكّرك بموعدك في *$clinicName*');

    final hasDoctor =
        doctorName.trim().isNotEmpty && doctorName.trim() != 'د.';
    if (hasDoctor) b.writeln('مع $doctorName');

    b.writeln('🗓 ${_formatDate(appointment.start)}');
    b.writeln('🕐 ${_formatTime(appointment.start)}');

    if (minutesBefore > 0) {
      b.writeln('⏰ الموعد ${_beforeLabel(minutesBefore)}.');
    }

    // عنوان وهاتف العيادة — يظهران فقط إن أُدخلا في الإعدادات
    if (clinicAddress != null && clinicAddress.trim().isNotEmpty) {
      b.writeln('📍 ${clinicAddress.trim()}');
    }
    if (clinicPhone != null && clinicPhone.trim().isNotEmpty) {
      b.writeln('📞 ${clinicPhone.trim()}');
    }

    b.writeln();
    b.writeln('نرجو الحضور قبل الموعد بخمس دقائق.');
    b.writeln('للتأكيد أو تعديل الموعد يمكنك الرد على هذه الرسالة.');

    if (footerNote != null && footerNote.trim().isNotEmpty) {
      b.writeln();
      b.write(footerNote.trim());
    } else {
      b.writeln();
      b.write('نتمنى لك دوام الصحة والعافية 💚');
    }
    return b.toString();
  }

  static String _beforeLabel(int minutes) {
    if (minutes < 60) return 'بعد $minutes دقيقة';
    if (minutes == 60) return 'بعد ساعة';
    if (minutes == 120) return 'بعد ساعتين';
    if (minutes == 1440) return 'بعد يوم';
    return 'بعد $minutes دقيقة';
  }

  static String _formatDate(DateTime d) {
    return arFullDate(d);
  }


  static String _formatTime(DateTime d) {
    final h = d.hour % 12 == 0 ? 12 : d.hour % 12;
    final m = d.minute.toString().padLeft(2, '0');
    final suffix = d.hour < 12 ? 'صباحاً' : 'مساءً';
    return '$h:$m $suffix';
  }

  /// فتح واتساب مع الرسالة جاهزة للإرسال
  static Future<bool> sendWhatsApp({
    required String phone,
    required String message,
  }) async {
    final cleaned = phone.replaceAll(RegExp(r'[^\d+]'), '');
    if (cleaned.isEmpty) return false;

    // أرقام واتساب تحتاج الصيغة الدولية بدون + ولا أصفار بادئة
    var normalized = cleaned;
    if (normalized.startsWith('+')) normalized = normalized.substring(1);
    if (normalized.startsWith('00')) normalized = normalized.substring(2);

    final uri = Uri.parse(
      'whatsapp://send?phone=$normalized&text=${Uri.encodeComponent(message)}',
    );
    try {
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
        return true;
      }
      // بديل: واجهة الويب
      final webUri = Uri.parse(
        'https://wa.me/$normalized?text=${Uri.encodeComponent(message)}',
      );
      await launchUrl(webUri, mode: LaunchMode.externalApplication);
      return true;
    } catch (e) {
      debugPrint('WhatsApp launch failed: $e');
      return false;
    }
  }

  /// نسخ الرسالة إلى الحافظة (بديل عند عدم وجود واتساب)
  static String clipboardText(String message) => message;
}
