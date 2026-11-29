import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:clinic_app/core/constant/app_route.dart';
import 'package:clinic_app/data/demo_data.dart';
import 'package:clinic_app/data/model/doctor_model.dart';
import 'package:clinic_app/data/model/filter_model.dart';
import 'package:clinic_app/data/model/speciality_model.dart';
import 'package:clinic_app/main.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class SpecialityController extends GetxController {
  late SpecialityModel _speciality;
  FilterModel? _selectedAvailability;
  FilterModel? _selectedConsultationType;
  FilterModel? _selectedGender;
  FilterModel? _selectedExperienceLevel;
  FilterModel? _selectedDoctorRating;
  final double _minPrice = 0;
  final double _maxPrice = 400;
  double _minPriceChanges = 0;
  double _maxPriceChanges = 400;
  bool _isLoading = false;
  final List<DoctorModel> _doctors = [];
  FilterModel? _selectedSortBy;
  final TextEditingController _search = TextEditingController();

  // Getters
  SpecialityModel get speciality => _speciality;
  FilterModel? get selectedAvailability => _selectedAvailability;
  FilterModel? get selectedConsultationType => _selectedConsultationType;
  FilterModel? get selectedGender => _selectedGender;
  FilterModel? get selectedExperienceLevel => _selectedExperienceLevel;
  FilterModel? get selectedDoctorRating => _selectedDoctorRating;
  double get minPrice => _minPrice;
  double get maxPrice => _maxPrice;
  double get minPriceChanges => _minPriceChanges;
  double get maxPriceChanges => _maxPriceChanges;
  bool get isLoading => _isLoading;
  List<DoctorModel> get doctors => _doctors;
  FilterModel? get selectedSortBy => _selectedSortBy;
  TextEditingController get search => _search;

  @override
  void onInit() {
    _speciality = Get.arguments["speciality"];
    _search.addListener(() {
      onLoadPopularDoctors();
    });
    debugPrint("Speciality: $_speciality");
    onLoadPopularDoctors();
    super.onInit();
  }

  Future<void> onLoadPopularDoctors() async {
    // 🧪 وضع البيانات المحلية: عند غياب Supabase نفلتر محلياً
    if (supabase == null) {
      _loadDemoDoctors();
      return;
    }
    try {
      _doctors.clear();
      setLoading(true);

      var query = supabase!
          .from('doctor')
          .select('*')
          .eq("speciality", _speciality.id);

      if (_selectedAvailability != null) {
        query = query.eq("availability", _selectedAvailability!.value);
      }

      if (_selectedGender != null) {
        query = query.eq("gender", _selectedGender!.value);
      }

      if (_minPriceChanges > _minPrice || _maxPriceChanges < _maxPrice) {
        query = query
            .gte("price", _minPriceChanges)
            .lte("price", _maxPriceChanges);
      }

      if (_search.text.isNotEmpty) {
        query = query.ilike("full_name", "%${_search.text}%");
      }

      PostgrestTransformBuilder<PostgrestList> sortedQuery;

      switch (_selectedSortBy?.value) {
        case "name_asc":
          sortedQuery = query.order("full_name", ascending: true);
          break;

        case "experience_asc":
          sortedQuery = query.order("experience_number", ascending: true);
          break;

        case "rating_asc":
          sortedQuery = query.order("rating_number", ascending: true);
          break;

        case "fee_asc":
          sortedQuery = query.order("price", ascending: true);
          break;

        case "availability":
          sortedQuery = query.order("availability", ascending: true);
          break;

        default:
          sortedQuery = query.order("full_name", ascending: true);
      }

      final data = await sortedQuery;

      if (data.isEmpty) {
        _loadDemoDoctors();
        return;
      }

      for (var element in data) {
        _doctors.add(DoctorModel.fromJson(element));
      }

      setLoading(false);
    } catch (e) {
      debugPrint("Error loading Doctor: $e");
      _loadDemoDoctors();
    }
  }

  /// تحميل أطباء التخصص من البيانات المحلية مع تطبيق الفلاتر والبحث
  void _loadDemoDoctors() {
    setLoading(false);
    _doctors.clear();
    var list = DemoData.doctorsBySpeciality(_speciality.id);

    if (_selectedAvailability != null) {
      list = list
          .where((d) => d['availability'] == _selectedAvailability!.value)
          .toList();
    }
    if (_selectedGender != null) {
      list = list.where((d) => d['gender'] == _selectedGender!.value).toList();
    }
    if (_minPriceChanges > _minPrice || _maxPriceChanges < _maxPrice) {
      list = list
          .where((d) =>
              (d['price'] as num) >= _minPriceChanges &&
              (d['price'] as num) <= _maxPriceChanges)
          .toList();
    }
    if (_search.text.isNotEmpty) {
      list = list
          .where((d) => (d['full_name'] as String).contains(_search.text))
          .toList();
    }

    switch (_selectedSortBy?.value) {
      case "name_asc":
        list.sort((a, b) => (a['full_name'] as String)
            .compareTo(b['full_name'] as String));
        break;
      case "experience_asc":
        list.sort((a, b) => (a['experience_number'] as int)
            .compareTo(b['experience_number'] as int));
        break;
      case "rating_asc":
        list.sort((a, b) =>
            (a['rating_number'] as int).compareTo(b['rating_number'] as int));
        break;
      case "fee_asc":
        list.sort((a, b) => (a['price'] as num).compareTo(b['price'] as num));
        break;
      default:
        break;
    }

    _doctors.addAll(list.map(DoctorModel.fromJson));
    update();
  }

  void setSelectedAvailability(FilterModel availability) {
    if (_selectedAvailability == availability) {
      _selectedAvailability = null;
    } else {
      _selectedAvailability = availability;
    }
    update();
  }

  void setSelectedConsultationType(FilterModel consultationType) {
    if (_selectedConsultationType == consultationType) {
      _selectedConsultationType = null;
    } else {
      _selectedConsultationType = consultationType;
    }
    update();
  }

  void setSelectedGender(FilterModel gender) {
    if (_selectedGender == gender) {
      _selectedGender = null;
    } else {
      _selectedGender = gender;
    }
    update();
  }

  void setSelectedExperienceLevel(FilterModel experienceLevel) {
    if (_selectedExperienceLevel == experienceLevel) {
      _selectedExperienceLevel = null;
    } else {
      _selectedExperienceLevel = experienceLevel;
    }
    update();
  }

  void setSelectedDoctorRating(FilterModel doctorRating) {
    if (_selectedDoctorRating == doctorRating) {
      _selectedDoctorRating = null;
    } else {
      _selectedDoctorRating = doctorRating;
    }
    update();
  }

  void setMinAndMaxPrice(double min, double max) {
    _minPriceChanges = min;
    _maxPriceChanges = max;
    update();
  }

  void onDetailView(DoctorModel doctor) =>
      Get.toNamed(AppRoute.doctorDetail, arguments: {"doctor": doctor});

  void setLoading(bool value) {
    _isLoading = value;
    update();
  }

  void setSelectedSortBy(FilterModel sortBy) {
    if (_selectedSortBy == sortBy) {
      _selectedSortBy = null;
    } else {
      _selectedSortBy = sortBy;
    }
    onLoadPopularDoctors();
  }

  void clearAllFilters() {
    _selectedAvailability = null;
    _selectedConsultationType = null;
    _selectedGender = null;
    _selectedExperienceLevel = null;
    _selectedDoctorRating = null;
    _minPriceChanges = _minPrice;
    _maxPriceChanges = _maxPrice;
    onLoadPopularDoctors();
  }
}
