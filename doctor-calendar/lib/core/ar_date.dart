/// تنسيق التواريخ بالعربية — بدون الاعتماد على حزمة intl للأشهر
/// (حتى يظهر «نوفمبر» بدل «Nov» في كل الشاشات).
library;

const List<String> arMonths = [
  'يناير', 'فبراير', 'مارس', 'أبريل', 'مايو', 'يونيو',
  'يوليو', 'أغسطس', 'سبتمبر', 'أكتوبر', 'نوفمبر', 'ديسمبر',
];

const List<String> arWeekdays = [
  'الاثنين', 'الثلاثاء', 'الأربعاء', 'الخميس',
  'الجمعة', 'السبت', 'الأحد',
];

const List<String> arWeekdaysShort = [
  'إث', 'ثل', 'أر', 'خم', 'جم', 'سب', 'أح',
];

String arMonth(DateTime d) => arMonths[d.month - 1];
String arMonthShort(DateTime d) => arMonths[d.month - 1];

String arWeekday(DateTime d) => arWeekdays[d.weekday - 1];
String arWeekdayShort(DateTime d) => arWeekdaysShort[d.weekday - 1];

/// «29 نوفمبر»
String arDayMonth(DateTime d) => '${d.day} ${arMonth(d)}';

/// «الأحد 29 نوفمبر»
String arFullDate(DateTime d) => '${arWeekday(d)} ${arDayMonth(d)}';

/// «الأحد 29 نوفمبر 2026»
String arFullDateYear(DateTime d) => '${arFullDate(d)} ${d.year}';

String _two(int n) => n.toString().padLeft(2, '0');

/// «7:00 صباحاً»
String arTime(DateTime d) {
  final h12 = d.hour % 12 == 0 ? 12 : d.hour % 12;
  final period = d.hour < 12 ? 'صباحاً' : 'مساءً';
  return '$h12:${_two(d.minute)} $period';
}

/// «7:00»
String arClock(DateTime d) {
  final h12 = d.hour % 12 == 0 ? 12 : d.hour % 12;
  return '$h12:${_two(d.minute)}';
}

/// «7:00 ص — 7:30 ص»
String arTimeRange(DateTime start, int minutes) {
  final end = start.add(Duration(minutes: minutes));
  final p1 = start.hour < 12 ? 'ص' : 'م';
  final p2 = end.hour < 12 ? 'ص' : 'م';
  final same = p1 == p2;
  return '${arClock(start)} $p1 — ${arClock(end)}${same ? '' : ' $p2'}';
}

/// رسالة زمنية نسبية: «بعد ٣ ساعات»
String arWhen(DateTime start) {
  final diff = start.difference(DateTime.now());
  if (diff.isNegative) return 'مضى الموعد';
  if (diff.inMinutes < 60) return 'بعد ${diff.inMinutes} دقيقة';
  if (diff.inHours < 24) return 'بعد ${diff.inHours} ساعة';
  return 'بعد ${diff.inDays} يوم';
}
