// =====================================================================
// بيانات تجريبية محلية — تعمل دون إنترنت أو قاعدة بيانات
// ---------------------------------------------------------------------
// تُستخدم تلقائياً عندما لا يمكن الاتصال بـ Supabase (مثلاً أثناء
// التطوير أو العرض التجريبي)، وتُبنى بنفس شكل صفوف قاعدة البيانات
// حتى تمر عبر نفس النماذج (SpecialityModel / DoctorModel) دون تغيير.
// =====================================================================

class DemoData {
  DemoData._();

  /// صفوف جدول speciality بنفس أعمدة قاعدة البيانات
  static List<Map<String, dynamic>> get specialities => [
        {
          'id': 1,
          'name': 'طب الأسنان',
          'icon': 'assets/images/speciality/dental.svg',
          'is_active': true,
          'created_at': '2026-01-01T00:00:00Z',
        },
        {
          'id': 2,
          'name': 'الجلدية والتجميل',
          'icon': 'assets/images/speciality/sparkles.svg',
          'is_active': true,
          'created_at': '2026-01-01T00:00:00Z',
        },
        {
          'id': 3,
          'name': 'الباطنية',
          'icon': 'assets/images/speciality/heartbeat.svg',
          'is_active': true,
          'created_at': '2026-01-01T00:00:00Z',
        },
        {
          'id': 4,
          'name': 'طب الأطفال',
          'icon': 'assets/images/speciality/baby-carriage.svg',
          'is_active': true,
          'created_at': '2026-01-01T00:00:00Z',
        },
        {
          'id': 5,
          'name': 'العيون',
          'icon': 'assets/images/speciality/eye.svg',
          'is_active': true,
          'created_at': '2026-01-01T00:00:00Z',
        },
        {
          'id': 6,
          'name': 'العظام والمفاصل',
          'icon': 'assets/images/speciality/bone.svg',
          'is_active': true,
          'created_at': '2026-01-01T00:00:00Z',
        },
      ];

  static Map<String, dynamic> _spec(int id) =>
      specialities.firstWhere((s) => s['id'] == id);

  /// صفوف جدول doctor مع الكائن المرتبط spec (كما يعيده select الانضمام)
  static List<Map<String, dynamic>> get doctors => [
        {
          'id': 1,
          'full_name': 'د. أحمد الشريف',
          'image': '',
          'description':
              'أخصائي طب وتجميل الأسنان بخبرة واسعة في زراعة وتقويم الأسنان.',
          'gender': 'male',
          'speciality': 1,
          'price': 150,
          'experience_number': 12,
          'rating_number': 320,
          'patient_number': 4500,
          'availability': 'متاح',
          'status': 'online',
          'created_at': '2026-01-01T00:00:00Z',
          'spec': _spec(1),
        },
        {
          'id': 2,
          'full_name': 'د. سارة خليل',
          'image': '',
          'description':
              'أخصائية الجلدية والتجميل والليزر، خبرة في علاج مشاكل البشرة والشعر.',
          'gender': 'female',
          'speciality': 2,
          'price': 200,
          'experience_number': 9,
          'rating_number': 215,
          'patient_number': 3100,
          'availability': 'متاح',
          'status': 'online',
          'created_at': '2026-01-01T00:00:00Z',
          'spec': _spec(2),
        },
        {
          'id': 3,
          'full_name': 'د. محمد العتيبي',
          'image': '',
          'description': 'استشاري الباطنية، متخصص في أمراض القلب والضغط والسكري.',
          'gender': 'male',
          'speciality': 3,
          'price': 120,
          'experience_number': 15,
          'rating_number': 189,
          'patient_number': 5200,
          'availability': 'متاح',
          'status': 'active',
          'created_at': '2026-01-01T00:00:00Z',
          'spec': _spec(3),
        },
        {
          'id': 4,
          'full_name': 'د. ليلى حسن',
          'image': '',
          'description':
              'أخصائية طب الأطفال وحديثي الولادة، متابعة نمو وتغذية الأطفال.',
          'gender': 'female',
          'speciality': 4,
          'price': 100,
          'experience_number': 11,
          'rating_number': 402,
          'patient_number': 6100,
          'availability': 'متاح',
          'status': 'online',
          'created_at': '2026-01-01T00:00:00Z',
          'spec': _spec(4),
        },
        {
          'id': 5,
          'full_name': 'د. عمر فاروق',
          'image': '',
          'description':
              'أخصائي العيون وجراحات المياه البيضاء وتصحيح النظر بالليزك.',
          'gender': 'male',
          'speciality': 5,
          'price': 180,
          'experience_number': 13,
          'rating_number': 156,
          'patient_number': 2800,
          'availability': 'متاح',
          'status': 'active',
          'created_at': '2026-01-01T00:00:00Z',
          'spec': _spec(5),
        },
        {
          'id': 6,
          'full_name': 'د. هدى منصور',
          'image': '',
          'description':
              'أخصائية العظام والمفاصل، علاج آلام الظهر والركب وإصابات الملاعب.',
          'gender': 'female',
          'speciality': 6,
          'price': 170,
          'experience_number': 10,
          'rating_number': 278,
          'patient_number': 3900,
          'availability': 'متاح',
          'status': 'active',
          'created_at': '2026-01-01T00:00:00Z',
          'spec': _spec(6),
        },
      ];

  static List<Map<String, dynamic>> doctorsBySpeciality(int specialityId) =>
      doctors.where((d) => d['speciality'] == specialityId).toList();

  static List<Map<String, dynamic>> get onlineDoctors =>
      doctors.where((d) => d['status'] == 'online').toList();
}
