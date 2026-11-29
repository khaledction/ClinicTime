import 'dart:convert';

import 'package:flutter/material.dart';

enum AppointmentStatus { scheduled, completed, cancelled }

extension AppointmentStatusX on AppointmentStatus {
  String get label => switch (this) {
        AppointmentStatus.scheduled => 'محجوز',
        AppointmentStatus.completed => 'تمت الزيارة',
        AppointmentStatus.cancelled => 'ملغى',
      };

  Color get color => switch (this) {
        AppointmentStatus.scheduled => const Color(0xFF0E8B8B),
        AppointmentStatus.completed => const Color(0xFF12A67A),
        AppointmentStatus.cancelled => const Color(0xFF9AAFB3),
      };

  Color get softColor => switch (this) {
        AppointmentStatus.scheduled => const Color(0xFFE6F5F4),
        AppointmentStatus.completed => const Color(0xFFE4F7F0),
        AppointmentStatus.cancelled => const Color(0xFFF0F4F4),
      };

  String get storage => name;

  static AppointmentStatus fromStorage(String? value) => switch (value) {
        'completed' => AppointmentStatus.completed,
        'cancelled' => AppointmentStatus.cancelled,
        _ => AppointmentStatus.scheduled,
      };
}

class Appointment {
  final String id;
  final String patientName;
  final String? phone;
  final DateTime start;
  final int durationMinutes;
  final String? note;
  final AppointmentStatus status;
  final double paidAmount;
  final String currency; // 'SYP' | 'USD'
  final bool reminderEnabled;
  final int reminderMinutesBefore;
  final DateTime? visitedAt;

  Appointment({
    required this.id,
    required this.patientName,
    this.phone,
    required this.start,
    this.durationMinutes = 30,
    this.note,
    this.status = AppointmentStatus.scheduled,
    this.paidAmount = 0,
    this.currency = 'SYP',
    this.reminderEnabled = true,
    this.reminderMinutesBefore = 60,
    this.visitedAt,
  });

  DateTime get end => start.add(Duration(minutes: durationMinutes));
  bool get isPaid => paidAmount > 0;
  bool get isCancelled => status == AppointmentStatus.cancelled;
  bool get isCompleted => status == AppointmentStatus.completed;

  /// هل يتقاطع هذا الموعد مع موعد آخر؟
  /// المواعيد الملغاة لا تُحتسب في التعارض.
  bool conflictsWith(Appointment other) {
    if (isCancelled || other.isCancelled) return false;
    if (identical(this, other) || id == other.id) return false;
    return start.isBefore(other.end) && other.start.isBefore(end);
  }

  Appointment copyWith({
    String? patientName,
    String? phone,
    DateTime? start,
    int? durationMinutes,
    String? note,
    AppointmentStatus? status,
    double? paidAmount,
    String? currency,
    bool? reminderEnabled,
    int? reminderMinutesBefore,
    DateTime? visitedAt,
    bool clearVisitedAt = false,
    bool clearPhone = false,
    bool clearNote = false,
  }) {
    return Appointment(
      id: id,
      patientName: patientName ?? this.patientName,
      phone: clearPhone ? null : (phone ?? this.phone),
      start: start ?? this.start,
      durationMinutes: durationMinutes ?? this.durationMinutes,
      note: clearNote ? null : (note ?? this.note),
      status: status ?? this.status,
      paidAmount: paidAmount ?? this.paidAmount,
      currency: currency ?? this.currency,
      reminderEnabled: reminderEnabled ?? this.reminderEnabled,
      reminderMinutesBefore:
          reminderMinutesBefore ?? this.reminderMinutesBefore,
      visitedAt: clearVisitedAt ? null : (visitedAt ?? this.visitedAt),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'patientName': patientName,
        'phone': phone,
        'start': start.toIso8601String(),
        'durationMinutes': durationMinutes,
        'note': note,
        'status': status.storage,
        'paidAmount': paidAmount,
        'currency': currency,
        'reminderEnabled': reminderEnabled,
        'reminderMinutesBefore': reminderMinutesBefore,
        'visitedAt': visitedAt?.toIso8601String(),
      };

  factory Appointment.fromJson(Map<String, dynamic> json) => Appointment(
        id: json['id'] as String,
        patientName: json['patientName'] as String,
        phone: json['phone'] as String?,
        start: DateTime.parse(json['start'] as String),
        durationMinutes: (json['durationMinutes'] as num?)?.toInt() ?? 30,
        note: json['note'] as String?,
        status: AppointmentStatusX.fromStorage(json['status'] as String?),
        paidAmount: (json['paidAmount'] as num?)?.toDouble() ?? 0,
        currency: (json['currency'] as String?) ?? 'SYP',
        reminderEnabled: (json['reminderEnabled'] as bool?) ?? true,
        reminderMinutesBefore:
            (json['reminderMinutesBefore'] as num?)?.toInt() ?? 60,
        visitedAt: json['visitedAt'] == null
            ? null
            : DateTime.parse(json['visitedAt'] as String),
      );

  static String encodeList(List<Appointment> items) =>
      jsonEncode(items.map((e) => e.toJson()).toList());

  static List<Appointment> decodeList(String? raw) {
    if (raw == null || raw.isEmpty) return [];
    try {
      final list = jsonDecode(raw) as List;
      return list
          .map((e) => Appointment.fromJson(Map<String, dynamic>.from(e)))
          .toList();
    } catch (_) {
      return [];
    }
  }
}
