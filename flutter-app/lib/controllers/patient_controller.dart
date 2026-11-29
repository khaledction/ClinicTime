import 'dart:developer';

import 'package:flutter/cupertino.dart';
import 'package:get/get.dart';
import 'package:clinic_app/core/constant/app_route.dart';
import 'package:clinic_app/data/model/doctor_model.dart';
import 'package:clinic_app/data/model/patient_model.dart';
import 'package:clinic_app/main.dart';
import '../data/local_store.dart';
import '../data/model/appointment_model.dart';
import '../data/model/feel_model.dart';
import '../data/model/filter_model.dart';

class PatientController extends GetxController {
  final GlobalKey<FormState> _patientFormKey = GlobalKey<FormState>();
  final TextEditingController _fullName = TextEditingController(
    text: "Tassnim Test",
  );
  final TextEditingController _email = TextEditingController(
    text: "tassnim@gmail.com",
  );
  final TextEditingController _phoneNumber = TextEditingController(
    text: "12345678",
  );
  FilterModel? _selectedGender;
  final TextEditingController _age = TextEditingController(text: "24");
  final TextEditingController _detail = TextEditingController();
  late DoctorModel _doctor;
  late FilterModel? _selectedConsultationType;
  late String? _selectedTime;
  late FeelModel? _selectedFee;
  late DateTime? _date;
  bool _isLoading = false;
  PatientModel? _patientInserted;

  // Getters
  GlobalKey<FormState> get patientFormKey => _patientFormKey;
  TextEditingController get fullName => _fullName;
  TextEditingController get email => _email;
  TextEditingController get phoneNumber => _phoneNumber;
  FilterModel? get selectedGender => _selectedGender;
  TextEditingController get age => _age;
  TextEditingController get detail => _detail;
  bool get isLoading => _isLoading;

  @override
  void onInit() {
    onLoadArguments();
    super.onInit();
  }

  void onLoadArguments() {
    _doctor = Get.arguments["doctor"];
    _selectedConsultationType = Get.arguments["consultationType"];
    _selectedTime = Get.arguments["time"];
    _selectedFee = Get.arguments["fee"];
    _date = Get.arguments["date"];
    debugPrint(
      "Patient Doctor: ${_doctor.name} \n Consultation Type: ${_selectedConsultationType?.name}  \n Time: $_selectedTime \n Fee: ${_selectedFee?.name} \n Date: $_date",
    );
  }

  void onBooking() {
    if (_patientFormKey.currentState!.validate()) {
      if (_selectedGender == null) {
        Get.snackbar("Error", "Please select gender");
      } else {
        insertPatient();
      }
    } else {
      debugPrint("Validation Failed");
    }
  }

  void insertPatient() async {
    // 🧪 وضع محلي: بدون قاعدة بيانات
    if (supabase == null) {
      final patientId = await LocalStore.addPatient({
        'full_name': _fullName.text,
        'email': _email.text,
        'phone_number': int.tryParse(_phoneNumber.text) ?? 0,
        'gender': _selectedGender!.value,
        'age': int.parse(_age.text),
        'detail': _detail.text,
      });
      _patientInserted = PatientModel(
        fullName: _fullName.text,
        email: _email.text,
        phoneNumber: int.tryParse(_phoneNumber.text) ?? 0,
        gender: _selectedGender!.value,
        age: int.parse(_age.text),
        detail: _detail.text,
      );
      insertAppointment(patientId);
      return;
    }
    try {
      PatientModel patient = PatientModel(
        fullName: _fullName.text,
        email: _email.text,
        phoneNumber: int.tryParse(_phoneNumber.text) ?? 0,
        gender: _selectedGender!.value,
        age: int.parse(_age.text),
        detail: _detail.text,
      );
      final response = await supabase!
          .from("patient")
          .insert(patient.toJson())
          .select()
          .single();
      int patientId = response['id'];
      _patientInserted = PatientModel.fromJson(response);
      insertAppointment(patientId);
    } catch (e) {
      debugPrint("Error inserting patient: $e");
    }
  }

  void insertAppointment(int patientId) async {
    // 🧪 وضع محلي: حفظ الموعد في التخزين المحلي وإكمال التجربة
    if (supabase == null) {
      setLoading(true);
      await LocalStore.addAppointment({
        'date': _date!.toIso8601String(),
        'time': _selectedTime,
        'patient_id': patientId,
        'doctor_id': _doctor.id,
        'user_id': 'local-user',
        'consultation_type': _selectedConsultationType!.value,
        'consultation_fee': _selectedFee?.value,
        'status': 'pending',
        'created_at': DateTime.now().toIso8601String(),
      });
      setLoading(false);
      Get.offAllNamed(
        AppRoute.successAppointment,
        arguments: {
          "doctor": _doctor,
          "patient": _patientInserted,
          "time": _selectedTime,
          "date": _date,
        },
      );
      return;
    }
    try {
      setLoading(true);
      final userId = supabase!.auth.currentUser?.id ?? '';
      AppointmentModel appointment = AppointmentModel(
        patientId: patientId,
        doctorId: _doctor.id,
        consultationType: _selectedConsultationType!.value,
        time: _selectedTime!,
        consultationFee: _selectedFee?.value,
        date: _date!.toIso8601String(),
        userId: userId,
        status: "pending",
      );

      debugPrint("Inserting appointment: $appointment");

      final response = await supabase!
          .from("appointment")
          .insert(appointment.toJson())
          .select()
          .single();

      log("appointment inserted: $response");
      setLoading(false);
      Get.offAllNamed(
        AppRoute.successAppointment,
        arguments: {
          "doctor": _doctor,
          "patient": _patientInserted,
          "time": _selectedTime,
          "date": _date,
        },
      );
    } catch (e) {
      debugPrint("Error inserting appointment: $e");
      setLoading(false);
    }
  }

  void setSelectedGender(FilterModel item) {
    if (_selectedGender == item) {
      _selectedGender = null;
    } else {
      _selectedGender = item;
    }
    update();
  }

  @override
  void onClose() {
    _fullName.dispose();
    _email.dispose();
    _phoneNumber.dispose();
    _age.dispose();
    _detail.dispose();
    super.onClose();
  }

  void setLoading(bool value) {
    _isLoading = value;
    update();
  }
}
