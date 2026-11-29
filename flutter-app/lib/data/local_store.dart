// =====================================================================
// مخزن محلي بسيط للمواعيد — يُستخدم في وضع البيانات التجريبية
// (بدون Supabase / بدون إنترنت)
// =====================================================================

import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

class LocalStore {
  LocalStore._();

  static const String _appointmentsKey = 'clinic_local_appointments';
  static const String _patientsKey = 'clinic_local_patients';

  static Future<List<Map<String, dynamic>>> getAppointments() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_appointmentsKey);
    if (raw == null || raw.isEmpty) return [];
    try {
      return (jsonDecode(raw) as List)
          .map((e) => Map<String, dynamic>.from(e))
          .toList();
    } catch (_) {
      return [];
    }
  }

  static Future<void> saveAppointments(
      List<Map<String, dynamic>> appointments) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_appointmentsKey, jsonEncode(appointments));
  }

  static Future<int> addAppointment(Map<String, dynamic> appointment) async {
    final list = await getAppointments();
    final nextId = list.isEmpty
        ? 1
        : (list.map((e) => e['id'] as int).reduce((a, b) => a > b ? a : b) + 1);
    final row = {...appointment, 'id': nextId};
    list.add(row);
    await saveAppointments(list);
    return nextId;
  }

  static Future<void> updateAppointmentStatus(int id, String status) async {
    final list = await getAppointments();
    for (final a in list) {
      if (a['id'] == id) a['status'] = status;
    }
    await saveAppointments(list);
  }

  static Future<int> addPatient(Map<String, dynamic> patient) async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_patientsKey);
    final list = raw == null || raw.isEmpty
        ? <Map<String, dynamic>>[]
        : (jsonDecode(raw) as List)
            .map((e) => Map<String, dynamic>.from(e))
            .toList();
    final nextId = list.isEmpty
        ? 1
        : (list.map((e) => e['id'] as int).reduce((a, b) => a > b ? a : b) + 1);
    list.add({...patient, 'id': nextId});
    await prefs.setString(_patientsKey, jsonEncode(list));
    return nextId;
  }
}
