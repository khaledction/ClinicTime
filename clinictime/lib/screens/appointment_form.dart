import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/theme.dart';
import '../models/appointment.dart';
import '../services/clinic_store.dart';
import '../widgets/ui.dart';

class AppointmentFormResult {
  const AppointmentFormResult({required this.appointment, required this.isNew});
  final Appointment appointment;
  final bool isNew;
}

/// نموذج إضافة / تعديل موعد
Future<AppointmentFormResult?> showAppointmentForm(
  BuildContext context, {
  required ClinicStore store,
  Appointment? existing,
  DateTime? initialDate,
  DateTime? initialTime,
}) {
  return showModalBottomSheet<AppointmentFormResult>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (_) => AppointmentForm(
      store: store,
      existing: existing,
      initialDate: initialDate,
      initialTime: initialTime,
    ),
  );
}

class AppointmentForm extends StatefulWidget {
  const AppointmentForm({
    super.key,
    required this.store,
    this.existing,
    this.initialDate,
    this.initialTime,
  });

  final ClinicStore store;
  final Appointment? existing;
  final DateTime? initialDate;
  final DateTime? initialTime;

  @override
  State<AppointmentForm> createState() => _AppointmentFormState();
}

class _AppointmentFormState extends State<AppointmentForm> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _name;
  late final TextEditingController _phone;
  late final TextEditingController _note;

  late DateTime _date;
  late TimeOfDay _time;
  late int _duration;
  late bool _reminder;
  late int _reminderBefore;
  Appointment? _conflict;

  /// «المزيد من الخيارات» — مطوي افتراضياً لسرعة الإدخال
  bool _more = false;

  bool get _isEditing => widget.existing != null;

  @override
  void initState() {
    super.initState();
    final base = widget.existing?.start ?? widget.initialDate ?? DateTime.now();
    _date = DateTime(base.year, base.month, base.day);
    final t = widget.existing?.start ?? widget.initialTime ?? DateTime.now();
    _time = TimeOfDay(
      hour: widget.existing != null ? t.hour : (t.hour + 1),
      minute: widget.existing != null ? t.minute : 0,
    );
    _name = TextEditingController(text: widget.existing?.patientName ?? '');
    _phone = TextEditingController(text: widget.existing?.phone ?? '');
    _note = TextEditingController(text: widget.existing?.note ?? '');
    _duration = widget.existing?.durationMinutes ?? widget.store.defaultDuration;
    _reminder = widget.existing?.reminderEnabled ?? widget.store.reminderDefault;
    _reminderBefore =
        widget.existing?.reminderMinutesBefore ?? widget.store.reminderBefore;
    // عند التعديل: إذا كان في الموعد بيانات إضافية، افتح «المزيد» تلقائياً
    final e = widget.existing;
    _more = e != null &&
        ((e.phone != null && e.phone!.isNotEmpty) ||
            (e.note != null && e.note!.isNotEmpty) ||
            e.durationMinutes != widget.store.defaultDuration);
    _checkConflict();
  }

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    _note.dispose();
    super.dispose();
  }

  DateTime get _start => DateTime(
        _date.year, _date.month, _date.day, _time.hour, _time.minute);

  void _checkConflict() {
    final c = widget.store.findConflict(
      start: _start,
      duration: _duration,
      ignoreId: widget.existing?.id,
    );
    setState(() => _conflict = c);
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime.now().subtract(const Duration(days: 365)),
      lastDate: DateTime.now().add(const Duration(days: 730)),
      builder: (context, child) => Theme(
        data: Theme.of(context).copyWith(
          colorScheme: const ColorScheme.light(
            primary: AppColors.primary,
            onPrimary: Colors.white,
            surface: Colors.white,
            onSurface: AppColors.ink,
          ),
        ),
        child: child!,
      ),
    );
    if (picked != null) {
      setState(() => _date = picked);
      _checkConflict();
    }
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _time,
      builder: (context, child) => Theme(
        data: Theme.of(context).copyWith(
          colorScheme: const ColorScheme.light(
            primary: AppColors.primary,
            onPrimary: Colors.white,
            surface: Colors.white,
            onSurface: AppColors.ink,
          ),
        ),
        child: MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(alwaysUse24HourFormat: false),
          child: child!,
        ),
      ),
    );
    if (picked != null) {
      setState(() => _time = picked);
      _checkConflict();
    }
  }

  void _quickTime(int hour, int minute) {
    setState(() => _time = TimeOfDay(hour: hour, minute: minute));
    _checkConflict();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    if (_conflict != null && !_isEditing) {
      _showConflictDialog();
      return;
    }
    if (_conflict != null && _isEditing) {
      _showConflictDialog();
      return;
    }
    _commit();
  }

  void _showConflictDialog() {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: const BoxDecoration(
                color: AppColors.warningSoft,
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.warning_amber_rounded,
                  color: AppColors.warning, size: 22),
            ),
            const SizedBox(width: 10),
            const Text('تعارض في الموعد', style: TextStyle(fontSize: 16)),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'يوجد موعد آخر في نفس الفترة:',
              style: const TextStyle(fontSize: 13.5, color: AppColors.inkSoft),
            ),
            const Gap(10),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.mintSoft,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _conflict!.patientName,
                    style: const TextStyle(
                        fontWeight: FontWeight.w700, fontSize: 14),
                  ),
                  const Gap(3),
                  Text(
                    _rangeLabel(_conflict!),
                    style: const TextStyle(
                        fontSize: 12.5, color: AppColors.inkSoft),
                  ),
                ],
              ),
            ),
            const Gap(12),
            const Text(
              'يمكنك اختيار وقت آخر، أو المتابعة على أي حال.',
              style: TextStyle(fontSize: 12.5, color: AppColors.inkSoft),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('تغيير الوقت'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              _commit();
            },
            style: TextButton.styleFrom(foregroundColor: AppColors.warning),
            child: const Text('متابعة على أي حال'),
          ),
        ],
      ),
    );
  }

  String _rangeLabel(Appointment a) {
    String fmt(DateTime d) {
      final h = d.hour % 12 == 0 ? 12 : d.hour % 12;
      final m = d.minute.toString().padLeft(2, '0');
      return '$h:$m${d.hour < 12 ? ' ص' : ' م'}';
    }

    return '${fmt(a.start)} — ${fmt(a.end)}';
  }

  void _commit() {
    final appointment = Appointment(
      id: widget.existing?.id ??
          DateTime.now().microsecondsSinceEpoch.toString(),
      patientName: _name.text.trim(),
      phone: _phone.text.trim().isEmpty ? null : _phone.text.trim(),
      start: _start,
      durationMinutes: _duration,
      note: _note.text.trim().isEmpty ? null : _note.text.trim(),
      status: widget.existing?.status ?? AppointmentStatus.scheduled,
      paidAmount: widget.existing?.paidAmount ?? 0,
      currency: widget.existing?.currency ?? widget.store.currency,
      reminderEnabled: _reminder,
      reminderMinutesBefore: _reminderBefore,
      visitedAt: widget.existing?.visitedAt,
    );
    Navigator.pop(
      context,
      AppointmentFormResult(appointment: appointment, isNew: !_isEditing),
    );
  }

  /// ملخص ما هو مضبوط داخل «المزيد» — ليظهر في الزر دون فتحه
  String get _moreHint {
    final parts = <String>[];
    if (_phone.text.trim().isNotEmpty) parts.add('هاتف');
    if (_duration != widget.store.defaultDuration) parts.add('$_duration د');
    if (_note.text.trim().isNotEmpty) parts.add('ملاحظة');
    if (_reminder != widget.store.reminderDefault) parts.add('تذكير');
    return parts.isEmpty ? 'هاتف · مدة · ملاحظة · تذكير' : parts.join(' · ');
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Padding(
      padding: EdgeInsets.only(bottom: bottomInset),
      child: DraggableScrollableSheet(
        initialChildSize: 0.9,
        minChildSize: 0.55,
        maxChildSize: 0.96,
        expand: false,
        builder: (context, scrollController) => Column(
          children: [
            const SizedBox(height: 10),
            Container(
              width: 42,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.line,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            Expanded(
              child: Form(
                key: _formKey,
                child: ListView(
                  controller: scrollController,
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
                  children: [
                    Row(
                      children: [
                        Text(
                          _isEditing ? 'تعديل الموعد' : 'موعد جديد',
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const Spacer(),
                        IconPill(
                          icon: Icons.close_rounded,
                          onTap: () => Navigator.pop(context),
                        ),
                      ],
                    ),
                    const Gap(20),

                    // -------- المريض
                    const _Label('اسم المريض'),
                    TextFormField(
                      controller: _name,
                      textInputAction: TextInputAction.next,
                      decoration: const InputDecoration(
                        hintText: 'مثال: أحمد محمد',
                        prefixIcon: Icon(Icons.person_outline_rounded,
                            color: AppColors.inkSoft),
                      ),
                      validator: (v) => (v == null || v.trim().isEmpty)
                          ? 'أدخل اسم المريض'
                          : null,
                    ),
                    const Gap(14),


                    // -------- التاريخ والوقت
                    Row(
                      children: [
                        Expanded(
                          child: _PickerTile(
                            icon: Icons.calendar_month_rounded,
                            label: 'التاريخ',
                            value: _dateLabel(_date),
                            onTap: _pickDate,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _PickerTile(
                            icon: Icons.schedule_rounded,
                            label: 'الوقت',
                            value: _timeLabel(_time),
                            onTap: _pickTime,
                          ),
                        ),
                      ],
                    ),
                    const Gap(10),

                    // أوقات سريعة
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (final t in const [
                          [9, 0], [9, 30], [10, 0], [10, 30],
                          [11, 0], [11, 30], [12, 0], [16, 0],
                          [16, 30], [17, 0], [17, 30], [18, 0],
                        ])
                          _QuickTimeChip(
                            hour: t[0],
                            minute: t[1],
                            selected: _time.hour == t[0] &&
                                _time.minute == t[1],
                            onTap: () => _quickTime(t[0], t[1]),
                          ),
                      ],
                    ),
                    const Gap(20),


                    // -------- تنبيه التعارض
                    AnimatedSize(
                      duration: const Duration(milliseconds: 220),
                      child: _conflict == null
                          ? const SizedBox.shrink()
                          : Container(
                              margin: const EdgeInsets.only(bottom: 14),
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: AppColors.warningSoft,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                    color: AppColors.warning
                                        .withValues(alpha: .35)),
                              ),
                              child: Row(
                                children: [
                                  const Icon(Icons.warning_amber_rounded,
                                      color: AppColors.warning, size: 20),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Text(
                                      'يتعارض مع موعد ${_conflict!.patientName} '
                                      '(${_rangeLabel(_conflict!)})',
                                      style: const TextStyle(
                                        fontSize: 12.5,
                                        color: Color(0xFF8A5B00),
                                        fontWeight: FontWeight.w600,
                                        height: 1.5,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                    ),

                    // -------- زر «المزيد» — الحقول الاختيارية مطويّة للسرعة
                    _MoreToggle(
                      expanded: _more,
                      hint: _moreHint,
                      onTap: () => setState(() => _more = !_more),
                    ),

                    AnimatedSize(
                      duration: const Duration(milliseconds: 220),
                      curve: Curves.easeOut,
                      child: !_more
                          ? const SizedBox(width: double.infinity)
                          : Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Gap(16),

                                const _Label('رقم الهاتف (لإرسال التذكير)'),
                                TextFormField(
                                  controller: _phone,
                                  keyboardType: TextInputType.phone,
                                  textDirection: TextDirection.ltr,
                                  inputFormatters: [
                                    FilteringTextInputFormatter.allow(
                                        RegExp(r'[0-9+\s]')),
                                  ],
                                  decoration: const InputDecoration(
                                    hintText: '+963 9xx xxx xxx',
                                    prefixIcon: Icon(Icons.phone_outlined,
                                        color: AppColors.inkSoft),
                                  ),
                                ),
                                const Gap(16),

                                const _Label('مدة الموعد'),
                                Wrap(
                                  spacing: 8,
                                  runSpacing: 8,
                                  children: [
                                    for (final d in const [15, 20, 30, 45, 60, 90])
                                      _DurationChip(
                                        minutes: d,
                                        selected: _duration == d,
                                        onTap: () {
                                          setState(() => _duration = d);
                                          _checkConflict();
                                        },
                                      ),
                                  ],
                                ),
                                const Gap(16),

                                const _Label('ملاحظة (اختياري)'),
                                TextFormField(
                                  controller: _note,
                                  maxLines: 2,
                                  decoration: const InputDecoration(
                                    hintText: 'مثال: مراجعة، تنظيف أسنان…',
                                    prefixIcon: Icon(Icons.notes_rounded,
                                        color: AppColors.inkSoft),
                                  ),
                                ),
                                const Gap(16),

                                Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 14, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: AppColors.mintSoft,
                                    borderRadius: BorderRadius.circular(14),
                                    border: Border.all(color: AppColors.line),
                                  ),
                                  child: SwitchListTile.adaptive(
                                    value: _reminder,
                                    onChanged: (v) =>
                                        setState(() => _reminder = v),
                                    contentPadding: EdgeInsets.zero,
                                    activeThumbColor: AppColors.primary,
                                    title: const Text(
                                      'تذكير المريض عبر واتساب',
                                      style: TextStyle(
                                          fontSize: 14,
                                          fontWeight: FontWeight.w700),
                                    ),
                                    subtitle: const Text(
                                      'رسالة جاهزة تُفتح قبل الموعد',
                                      style: TextStyle(
                                          fontSize: 11.5,
                                          color: AppColors.inkSoft),
                                    ),
                                  ),
                                ),
                                if (_reminder) ...[
                                  const Gap(10),
                                  const Text(
                                    'قبل الموعد بـ',
                                    style: TextStyle(
                                        fontSize: 12.5,
                                        fontWeight: FontWeight.w700,
                                        color: AppColors.inkSoft),
                                  ),
                                  const Gap(8),
                                  Wrap(
                                    spacing: 8,
                                    runSpacing: 8,
                                    children: [
                                      for (final m in const [15, 30, 60, 120, 1440])
                                        _ReminderChip(
                                          label: _reminderLabel(m),
                                          selected: _reminderBefore == m,
                                          onTap: () => setState(
                                              () => _reminderBefore = m),
                                        ),
                                    ],
                                  ),
                                ],
                              ],
                            ),
                    ),
                    const Gap(22),

                    ElevatedButton.icon(
                      onPressed: _save,
                      icon: Icon(
                          _isEditing
                              ? Icons.check_rounded
                              : Icons.add_rounded,
                          size: 20),
                      label: Text(_isEditing ? 'حفظ التعديلات' : 'إضافة الموعد'),
                    ),
                    const Gap(8),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _dateLabel(DateTime d) => _fmtDate(d);

  static String _fmtDate(DateTime d) {
    const months = [
      'يناير', 'فبراير', 'مارس', 'أبريل', 'مايو', 'يونيو',
      'يوليو', 'أغسطس', 'سبتمبر', 'أكتوبر', 'نوفمبر', 'ديسمبر',
    ];
    const weekdays = [
      'الاثنين', 'الثلاثاء', 'الأربعاء', 'الخميس', 'الجمعة', 'السبت', 'الأحد',
    ];
    return '${weekdays[(d.weekday - 1) % 7]} ${d.day} ${months[d.month - 1]}';
  }

  static String _timeLabel(TimeOfDay t) {
    final h = t.hourOfPeriod == 0 ? 12 : t.hourOfPeriod;
    final m = t.minute.toString().padLeft(2, '0');
    final suffix = t.period == DayPeriod.am ? 'صباحاً' : 'مساءً';
    return '$h:$m $suffix';
  }
}

class _Label extends StatelessWidget {
  const _Label(this.text);
  final String text;
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 8, right: 2),
        child: Text(
          text,
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: AppColors.inkSoft,
          ),
        ),
      );
}

class _PickerTile extends StatelessWidget {
  const _PickerTile({
    required this.icon,
    required this.label,
    required this.value,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final String value;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.mintSoft,
      borderRadius: BorderRadius.circular(AppRadius.field),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppRadius.field),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppRadius.field),
            border: Border.all(color: AppColors.line),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(icon, size: 16, color: AppColors.primary),
                  const SizedBox(width: 5),
                  Text(
                    label,
                    style: const TextStyle(
                      fontSize: 11.5,
                      color: AppColors.inkSoft,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 5),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: AppColors.ink,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _QuickTimeChip extends StatelessWidget {
  const _QuickTimeChip({
    required this.hour,
    required this.minute,
    required this.selected,
    required this.onTap,
  });

  final int hour;
  final int minute;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final h = hour % 12 == 0 ? 12 : hour % 12;
    final m = minute.toString().padLeft(2, '0');
    final suffix = hour < 12 ? 'ص' : 'م';

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: selected ? AppColors.primary : AppColors.card,
          borderRadius: BorderRadius.circular(AppRadius.pill),
          border: Border.all(
            color: selected ? AppColors.primary : AppColors.line,
            width: 1.3,
          ),
        ),
        child: Text(
          '$h:$m $suffix',
          style: TextStyle(
            fontSize: 12.5,
            fontWeight: FontWeight.w700,
            color: selected ? Colors.white : AppColors.inkSoft,
          ),
        ),
      ),
    );
  }
}

class _DurationChip extends StatelessWidget {
  const _DurationChip({
    required this.minutes,
    required this.selected,
    required this.onTap,
  });

  final int minutes;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: selected ? AppColors.primary : AppColors.card,
          borderRadius: BorderRadius.circular(AppRadius.pill),
          border: Border.all(
            color: selected ? AppColors.primary : AppColors.line,
            width: 1.3,
          ),
        ),
        child: Text(
          '$minutes د',
          style: TextStyle(
            fontSize: 12.5,
            fontWeight: FontWeight.w700,
            color: selected ? Colors.white : AppColors.inkSoft,
          ),
        ),
      ),
    );
  }
}


String _reminderLabel(int minutes) {
  if (minutes < 60) return '$minutes دقيقة';
  if (minutes == 60) return 'ساعة';
  if (minutes == 120) return 'ساعتان';
  if (minutes == 1440) return 'يوم';
  return '$minutes دقيقة';
}

class _ReminderChip extends StatelessWidget {
  const _ReminderChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(AppRadius.pill),
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
          decoration: BoxDecoration(
            gradient: selected ? AppColors.heroGradient : null,
            color: selected ? null : Colors.white,
            borderRadius: BorderRadius.circular(AppRadius.pill),
            border: Border.all(
              color: selected ? Colors.transparent : AppColors.line,
            ),
          ),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w700,
              color: selected ? Colors.white : AppColors.inkSoft,
            ),
          ),
        ),
      ),
    );
  }
}

/// زر «المزيد من الخيارات» — يفتح الحقول الاختيارية عند الحاجة فقط
class _MoreToggle extends StatelessWidget {
  const _MoreToggle({
    required this.expanded,
    required this.hint,
    required this.onTap,
  });

  final bool expanded;
  final String hint;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.line),
          ),
          child: Row(
            children: [
              Icon(
                expanded
                    ? Icons.expand_less_rounded
                    : Icons.add_circle_outline_rounded,
                size: 19,
                color: AppColors.primary,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      expanded ? 'خيارات أقل' : 'المزيد من الخيارات',
                      style: const TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w700,
                        color: AppColors.ink,
                      ),
                    ),
                    if (!expanded) ...[
                      const SizedBox(height: 2),
                      Text(
                        hint,
                        style: const TextStyle(
                          fontSize: 11,
                          color: AppColors.hint,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ],
                ),
              ),
              if (!expanded)
                const Icon(Icons.keyboard_arrow_down_rounded,
                    size: 20, color: AppColors.hint),
            ],
          ),
        ),
      ),
    );
  }
}
