import 'package:flutter_test/flutter_test.dart';

import 'package:clinictime/models/appointment.dart';
import 'package:clinictime/services/reminder_service.dart';

void main() {
  group('منطق منع تعارض المواعيد', () {
    Appointment make({
      required String id,
      required DateTime start,
      int minutes = 30,
      AppointmentStatus status = AppointmentStatus.scheduled,
    }) {
      return Appointment(
        id: id,
        patientName: 'مريض $id',
        start: start,
        durationMinutes: minutes,
        status: status,
      );
    }

    final base = DateTime(2026, 12, 1, 10, 0);

    test('موعدان متتاليان بلا تعارض', () {
      final a = make(id: '1', start: base);
      final b = make(id: '2', start: base.add(const Duration(minutes: 30)));
      expect(a.conflictsWith(b), isFalse);
      expect(b.conflictsWith(a), isFalse);
    });

    test('موعدان متداخلان يتعارضان', () {
      final a = make(id: '1', start: base);
      final b = make(id: '2', start: base.add(const Duration(minutes: 15)));
      expect(a.conflictsWith(b), isTrue);
    });

    test('موعد داخل موعد أطول يتعارض', () {
      final a = make(id: '1', start: base, minutes: 60);
      final b = make(id: '2', start: base.add(const Duration(minutes: 20)));
      expect(a.conflictsWith(b), isTrue);
    });

    test('الموعد الملغى لا يتعارض', () {
      final a = make(id: '1', start: base);
      final b = make(
        id: '2',
        start: base.add(const Duration(minutes: 10)),
        status: AppointmentStatus.cancelled,
      );
      expect(a.conflictsWith(b), isFalse);
    });

    test('الموعد مع نفسه لا يتعارض', () {
      final a = make(id: '1', start: base);
      expect(a.conflictsWith(a), isFalse);
    });
  });

  group('تسلسل البيانات', () {
    test('حفظ واستعادة موعد', () {
      final a = Appointment(
        id: 'x1',
        patientName: 'أحمد',
        phone: '+963999',
        start: DateTime(2026, 12, 5, 9, 30),
        durationMinutes: 45,
        status: AppointmentStatus.completed,
        paidAmount: 25000,
        currency: 'SYP',
      );
      final restored = Appointment.decodeList(
        Appointment.encodeList([a]),
      ).first;

      expect(restored.id, a.id);
      expect(restored.patientName, a.patientName);
      expect(restored.phone, a.phone);
      expect(restored.durationMinutes, 45);
      expect(restored.status, AppointmentStatus.completed);
      expect(restored.paidAmount, 25000);
      expect(restored.currency, 'SYP');
      expect(restored.start, a.start);
    });
  });

  group('رسالة التذكير عبر واتساب', () {
    final appt = Appointment(
      id: 'r1',
      patientName: 'أحمد محمد',
      phone: '0932111222',
      start: DateTime(2026, 12, 5, 9, 30),
      durationMinutes: 30,
    );

    test('تحتوي الاسم واسم العيادة والطبيب', () {
      final msg = ReminderService.buildMessage(
        appointment: appt,
        clinicName: 'عيادة الأمل',
        doctorName: 'د. خالد',
      );
      expect(msg, contains('أحمد محمد'));
      expect(msg, contains('عيادة الأمل'));
      expect(msg, contains('د. خالد'));
    });

    test('تُدرج العنوان والهاتف والتذييل عند توفّرها', () {
      final msg = ReminderService.buildMessage(
        appointment: appt,
        clinicName: 'عيادة الأمل',
        doctorName: 'د. خالد',
        clinicAddress: 'دمشق — المزة',
        clinicPhone: '+963112222333',
        footerNote: 'نراكم على خير',
      );
      expect(msg, contains('دمشق — المزة'));
      expect(msg, contains('+963112222333'));
      expect(msg, contains('نراكم على خير'));
    });

    test('لا تُدرج حقولاً فارغة', () {
      final msg = ReminderService.buildMessage(
        appointment: appt,
        clinicName: 'عيادة الأمل',
        doctorName: 'د. خالد',
        clinicAddress: '   ',
        clinicPhone: '',
        footerNote: '',
      );
      expect(msg.contains('📍'), isFalse);
      expect(msg.contains('📞'), isFalse);
      expect(msg, contains('الصحة والعافية')); // التذييل الافتراضي
    });

    test('توقيت التذكير يظهر في النص عند تحديده', () {
      final msg = ReminderService.buildMessage(
        appointment: appt,
        clinicName: 'عيادة الأمل',
        doctorName: 'د. خالد',
        minutesBefore: 60,
      );
      expect(msg, contains('⏰'));
      expect(msg, contains('ساعة'));
    });
  });
}
