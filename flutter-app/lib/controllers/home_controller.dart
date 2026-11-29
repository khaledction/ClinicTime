import 'package:flutter/rendering.dart';
import 'package:get/get.dart';
import 'package:clinic_app/core/constant/app_route.dart';
import 'package:clinic_app/data/model/doctor_model.dart';
import 'package:clinic_app/data/demo_data.dart';
import 'package:clinic_app/data/model/speciality_model.dart';
import 'package:clinic_app/main.dart';

class HomeController extends GetxController {
  final List<SpecialityModel> _specialities = [];
  bool _isLoading = false;
  bool _isLoadingPopularDoctors = false;
  final List<DoctorModel> _popularDoctors = [];
  final List<DoctorModel> _onlinesDoctors = [];
  bool _isLoadingOnlinesDoctors = false;

  // Getters
  List<SpecialityModel> get specialities => _specialities;
  bool get isLoading => _isLoading;
  bool get isLoadingPopularDoctors => _isLoadingPopularDoctors;
  List<DoctorModel> get popularDoctors => _popularDoctors;
  List<DoctorModel> get onlinesDoctors => _onlinesDoctors;
  bool get isLoadingOnlinesDoctors => _isLoadingOnlinesDoctors;

  @override
  void onInit() {
    onLoadData();
    onLoadPopularDoctors();
    onLoadOnlineDoctors();
    super.onInit();
  }

  Future<void> onLoadData() async {
    try {
      setLoading(true);
      var data = <Map<String, dynamic>>[];
      if (supabase != null) {
        final rows = await supabase!
            .from('speciality')
            .select('*')
            .eq('is_active', true);
        data = rows.map((e) => Map<String, dynamic>.from(e)).toList();
      }
      // 🧪 بيانات محلية عند غياب الاتصال — ليعمل التطبيق فور التشغيل
      if (data.isEmpty) data = DemoData.specialities;

      _specialities.clear();
      for (var element in data) {
        _specialities.add(SpecialityModel.fromJson(element));
      }
      setLoading(false);
    } catch (e) {
      debugPrint("Error loading data: $e");
      _specialities
        ..clear()
        ..addAll(DemoData.specialities.map(SpecialityModel.fromJson));
      setLoading(false);
    }
  }

  Future<void> onLoadPopularDoctors() async {
    try {
      setLoadingPopularDoctors(true);
      var data = <Map<String, dynamic>>[];
      if (supabase != null) {
        final rows = await supabase!
            .from('doctor')
            .select('*, spec:speciality!inner(*)')
            .limit(5);
        data = rows.map((e) => Map<String, dynamic>.from(e)).toList();
      }
      if (data.isEmpty) data = DemoData.doctors.take(5).toList();

      _popularDoctors.clear();
      for (var element in data) {
        _popularDoctors.add(DoctorModel.fromJson(element));
      }
      setLoadingPopularDoctors(false);
      (false);
    } catch (e) {
      debugPrint("Error loading Dcotor: $e");
      _popularDoctors
        ..clear()
        ..addAll(DemoData.doctors.take(5).map(DoctorModel.fromJson));
      setLoadingPopularDoctors(false);
      (false);
    }
  }

  Future<void> onLoadOnlineDoctors() async {
    try {
      setLoadingOnlinesDoctors(true);
      var data = <Map<String, dynamic>>[];
      if (supabase != null) {
        final rows = await supabase!
            .from('doctor')
            .select('*, spec:speciality!inner(*)')
            .eq("status", "online")
            .limit(5);
        data = rows.map((e) => Map<String, dynamic>.from(e)).toList();
      }
      if (data.isEmpty) data = DemoData.onlineDoctors;

      _onlinesDoctors.clear();
      for (var element in data) {
        _onlinesDoctors.add(DoctorModel.fromJson(element));
      }
      setLoadingOnlinesDoctors(false);
      (false);
    } catch (e) {
      debugPrint("Error loading online Dcotor: $e");
      _onlinesDoctors
        ..clear()
        ..addAll(DemoData.onlineDoctors.map(DoctorModel.fromJson));
      setLoadingOnlinesDoctors(false);
      (false);
    }
  }

  void onNavigateToSpeciality(SpecialityModel item) {
    Get.toNamed(AppRoute.speciality, arguments: {"speciality": item});
  }

  void onDetailView(DoctorModel doctor) =>
      Get.toNamed(AppRoute.doctorDetail, arguments: {"doctor": doctor});

  void setLoading(bool value) {
    _isLoading = value;
    update();
  }

  void setLoadingPopularDoctors(bool value) {
    _isLoadingPopularDoctors = value;
    update();
  }

  void setLoadingOnlinesDoctors(bool value) {
    _isLoadingOnlinesDoctors = value;
    update();
  }
}
