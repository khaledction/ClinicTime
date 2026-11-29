import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/appointment.dart';

/// مخزن المواعيد — يعمل محلياً بالكامل (بدون إنترنت أو خادم)
class ClinicStore extends ChangeNotifier {
  static const _kAppointments = 'ct_appointments';
  static const _kClinicName = 'ct_clinic_name';
  static const _kDoctorName = 'ct_doctor_name';
  static const _kCurrency = 'ct_currency';
  static const _kReminderDefault = 'ct_reminder_default';
  static const _kReminderBefore = 'ct_reminder_before';
  static const _kDefaultDuration = 'ct_default_duration';
  static const _kOnboarded = 'ct_onboarded';
  static const _kClinicAddress = 'ct_clinic_address';
  static const _kClinicPhone = 'ct_clinic_phone';
  static const _kFooterNote = 'ct_footer_note';
  static const _kQuickAmounts = 'ct_quick_amounts';

  final List<Appointment> _appointments = [];
  SharedPreferences? _prefs;

  String clinicName = 'عيادتي';
  String doctorName = 'د. ';
  String currency = 'SYP';
  bool reminderDefault = true;
  int reminderBefore = 60;
  int defaultDuration = 30;
  bool onboarded = false;

  // بيانات الرسالة
  String clinicAddress = '';
  String clinicPhone = '';
  String footerNote = '';

  /// قيم المبالغ السريعة لكل عملة — قابلة للضبط من الإعدادات
  List<int> quickAmountsSyp = const [5000, 10000, 15000, 25000, 50000];
  List<int> quickAmountsUsd = const [5, 10, 20, 30, 50];

  List<Appointment> get all => List.unmodifiable(_appointments);

  Future<void> load() async {
    _prefs = await SharedPreferences.getInstance();
    _appointments
      ..clear()
      ..addAll(Appointment.decodeList(_prefs!.getString(_kAppointments)));
    clinicName = _prefs!.getString(_kClinicName) ?? clinicName;
    doctorName = _prefs!.getString(_kDoctorName) ?? doctorName;
    currency = _prefs!.getString(_kCurrency) ?? currency;
    reminderDefault = _prefs!.getBool(_kReminderDefault) ?? reminderDefault;
    reminderBefore = _prefs!.getInt(_kReminderBefore) ?? reminderBefore;
    defaultDuration = _prefs!.getInt(_kDefaultDuration) ?? defaultDuration;
    onboarded = _prefs!.getBool(_kOnboarded) ?? false;
    clinicAddress = _prefs!.getString(_kClinicAddress) ?? '';
    clinicPhone = _prefs!.getString(_kClinicPhone) ?? '';
    footerNote = _prefs!.getString(_kFooterNote) ?? '';
    final qa = _prefs!.getString(_kQuickAmounts);
    if (qa != null) {
      final parts = qa.split(',').where((e) => e.trim().isNotEmpty);
      final syp = <int>[];
      final usd = <int>[];
      for (final part in parts) {
        final kv = part.split(':');
        if (kv.length != 2) continue;
        final v = int.tryParse(kv[1].trim());
        if (v == null) continue;
        (kv[0].trim() == 'USD' ? usd : syp).add(v);
      }
      if (syp.isNotEmpty) quickAmountsSyp = syp;
      if (usd.isNotEmpty) quickAmountsUsd = usd;
    }
    _sort();
    notifyListeners();
  }

  void _sort() => _appointments.sort((a, b) => a.start.compareTo(b.start));

  Future<void> _persist() async {
    await _prefs?.setString(_kAppointments, Appointment.encodeList(_appointments));
  }

  // ---------------------------------------------------------------- استعلامات

  List<Appointment> forDay(DateTime day) {
    final d = DateTime(day.year, day.month, day.day);
    return _appointments
        .where((a) => DateTime(a.start.year, a.start.month, a.start.day) == d)
        .toList();
  }

  List<Appointment> get today => forDay(DateTime.now());

  List<Appointment> get upcoming => _appointments
      .where((a) =>
          a.status == AppointmentStatus.scheduled &&
          a.start.isAfter(DateTime.now()))
      .toList();

  /// المواعيد التي تتقاطع مع الفترة المعطاة (للتحقق من التعارض)
  Appointment? findConflict({
    required DateTime start,
    required int duration,
    String? ignoreId,
  }) {
    final candidate = Appointment(
      id: ignoreId ?? '__candidate__',
      patientName: '',
      start: start,
      durationMinutes: duration,
    );
    for (final a in _appointments) {
      if (ignoreId != null && a.id == ignoreId) continue;
      if (candidate.conflictsWith(a)) return a;
    }
    return null;
  }

  // ---------------------------------------------------------------- تعديلات

  Future<void> add(Appointment appointment) async {
    _appointments.add(appointment);
    _sort();
    await _persist();
    notifyListeners();
  }

  Future<void> update(Appointment appointment) async {
    final i = _appointments.indexWhere((a) => a.id == appointment.id);
    if (i == -1) return;
    _appointments[i] = appointment;
    _sort();
    await _persist();
    notifyListeners();
  }

  Future<void> remove(String id) async {
    _appointments.removeWhere((a) => a.id == id);
    await _persist();
    notifyListeners();
  }

  Future<void> cancel(String id) async {
    final i = _appointments.indexWhere((a) => a.id == id);
    if (i == -1) return;
    _appointments[i] =
        _appointments[i].copyWith(status: AppointmentStatus.cancelled);
    await _persist();
    notifyListeners();
  }

  Future<void> completeWithPayment(String id, double amount) async {
    final i = _appointments.indexWhere((a) => a.id == id);
    if (i == -1) return;
    _appointments[i] = _appointments[i].copyWith(
      status: AppointmentStatus.completed,
      paidAmount: amount,
      visitedAt: DateTime.now(),
    );
    await _persist();
    notifyListeners();
  }

  // ---------------------------------------------------------------- إعدادات

  Future<void> saveSettings({
    String? clinic,
    String? doctor,
    String? curr,
    bool? reminder,
    int? reminderBeforeMin,
    int? duration,
    bool? isOnboarded,
    String? address,
    String? clinicTel,
    String? footer,
    List<int>? quickSyp,
    List<int>? quickUsd,
  }) async {
    if (clinic != null) {
      clinicName = clinic;
      await _prefs?.setString(_kClinicName, clinic);
    }
    if (doctor != null) {
      doctorName = doctor;
      await _prefs?.setString(_kDoctorName, doctor);
    }
    if (curr != null) {
      currency = curr;
      await _prefs?.setString(_kCurrency, curr);
    }
    if (reminder != null) {
      reminderDefault = reminder;
      await _prefs?.setBool(_kReminderDefault, reminder);
    }
    if (reminderBeforeMin != null) {
      reminderBefore = reminderBeforeMin;
      await _prefs?.setInt(_kReminderBefore, reminderBeforeMin);
    }
    if (duration != null) {
      defaultDuration = duration;
      await _prefs?.setInt(_kDefaultDuration, duration);
    }
    if (isOnboarded != null) {
      onboarded = isOnboarded;
      await _prefs?.setBool(_kOnboarded, isOnboarded);
    }
    if (address != null) {
      clinicAddress = address;
      await _prefs?.setString(_kClinicAddress, address);
    }
    if (clinicTel != null) {
      clinicPhone = clinicTel;
      await _prefs?.setString(_kClinicPhone, clinicTel);
    }
    if (footer != null) {
      footerNote = footer;
      await _prefs?.setString(_kFooterNote, footer);
    }
    if (quickSyp != null || quickUsd != null) {
      if (quickSyp != null) quickAmountsSyp = quickSyp;
      if (quickUsd != null) quickAmountsUsd = quickUsd;
      final encoded = [
        ...quickAmountsSyp.map((v) => 'SYP:$v'),
        ...quickAmountsUsd.map((v) => 'USD:$v'),
      ].join(',');
      await _prefs?.setString(_kQuickAmounts, encoded);
    }
    notifyListeners();
  }

  // ---------------------------------------------------------------- إحصاءات

  /// إجمالي ما استُلم في فترة (بالعملة المحددة)
  Map<String, double> incomeBetween(DateTime from, DateTime to) {
    final result = <String, double>{'SYP': 0, 'USD': 0};
    for (final a in _appointments) {
      if (a.status != AppointmentStatus.completed) continue;
      if (a.visitedAt == null) continue;
      if (a.visitedAt!.isBefore(from) || a.visitedAt!.isAfter(to)) continue;
      result[a.currency] = (result[a.currency] ?? 0) + a.paidAmount;
    }
    return result;
  }

  int completedCountBetween(DateTime from, DateTime to) => _appointments
      .where((a) =>
          a.status == AppointmentStatus.completed &&
          a.visitedAt != null &&
          !a.visitedAt!.isBefore(from) &&
          !a.visitedAt!.isAfter(to))
      .length;
}
