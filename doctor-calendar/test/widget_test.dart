import 'package:flutter_test/flutter_test.dart';

import 'package:doctor_calendar/models/appointment.dart';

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
}
