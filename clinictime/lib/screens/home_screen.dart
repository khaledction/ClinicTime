import 'package:flutter/material.dart';

import '../core/theme.dart';
import '../models/appointment.dart';
import '../services/clinic_store.dart';
import '../services/reminder_service.dart';
import '../widgets/appointment_tile.dart';
import '../widgets/date_strip.dart';
import '../widgets/ui.dart';
import 'appointment_form.dart';
import 'payment_sheet.dart';
import 'patient_details_sheet.dart';
import 'settings_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, required this.store});
  final ClinicStore store;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  DateTime _selected = DateTime.now();

  ClinicStore get store => widget.store;

  @override
  void initState() {
    super.initState();
    store.addListener(_onStoreChanged);
  }

  @override
  void dispose() {
    store.removeListener(_onStoreChanged);
    super.dispose();
  }

  void _onStoreChanged() {
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final dayAppointments = store.forDay(_selected);
    // «مواعيد اليوم» = كل مواعيد اليوم غير الملغاة (مكتملة أو محجوزة)
    final todayCount =
        store.today.where((a) => !a.isCancelled).length;

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        body: SafeArea(
          bottom: false,
          child: ListView(
            padding: const EdgeInsets.only(bottom: 100),
            children: [
              _header(todayCount),
              const Gap(16),
              DateStrip(
                selected: _selected,
                onSelect: (d) => setState(() => _selected = d),
                countFor: (d) => store
                    .forDay(d)
                    .where((a) => !a.isCancelled)
                    .length,
              ),
              const Gap(18),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: SectionHeader(
                  title: _dayTitle(_selected),
                  action: '${dayAppointments.length} موعد',
                ),
              ),
              const Gap(10),
              if (dayAppointments.isEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 20),
                  child: EmptyState(
                    icon: Icons.event_note_rounded,
                    title: 'لا مواعيد في هذا اليوم',
                    subtitle: 'أضف موعداً جديداً بالضغط على الزر أدناه',
                    actionLabel: 'إضافة موعد',
                    onAction: () => _addFor(_selected),
                  ),
                )
              else
                ..._timeline(dayAppointments),
            ],
          ),
        ),
        floatingActionButton: FloatingActionButton.extended(
          onPressed: () => _addFor(_selected),
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
          elevation: 3,
          icon: const Icon(Icons.add_rounded, size: 24),
          label: const Text(
            'موعد جديد',
            style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
          ),
        ),
      ),
    );
  }

  // ------------------------------------------------------------------ رأس الصفحة

  Widget _header(int todayCount) {
    final hour = DateTime.now().hour;
    final greeting = hour < 12
        ? 'صباح الخير'
        : hour < 17
            ? 'طاب نهارك'
            : 'مساء الخير';

    return Container(
      margin: const EdgeInsets.fromLTRB(16, 12, 16, 0),
      padding: const EdgeInsets.fromLTRB(18, 18, 18, 16),
      decoration: BoxDecoration(
        gradient: AppColors.heroGradient,
        borderRadius: BorderRadius.circular(24),
        boxShadow: AppShadows.raised,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(11),
                child: Image.asset(
                  'assets/images/logo.png',
                  width: 38,
                  height: 38,
                  fit: BoxFit.cover,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      greeting,
                      style: const TextStyle(
                        fontSize: 12,
                        color: Colors.white70,
                      ),
                    ),
                    Text(
                      store.doctorName.trim().isEmpty ||
                              store.doctorName.trim() == 'د.'
                          ? store.clinicName
                          : store.doctorName,
                      style: const TextStyle(
                        fontSize: 16.5,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              Material(
                color: Colors.white.withValues(alpha: .18),
                shape: const CircleBorder(),
                child: InkWell(
                  customBorder: const CircleBorder(),
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => SettingsScreen(store: store),
                    ),
                  ),
                  child: const Padding(
                    padding: EdgeInsets.all(9),
                    child: Icon(Icons.settings_rounded,
                        size: 20, color: Colors.white),
                  ),
                ),
              ),
            ],
          ),
          const Gap(16),
          Row(
            children: [
              _HeaderStat(
                icon: Icons.today_rounded,
                value: '$todayCount',
                label: 'مواعيد اليوم',
              ),
              Container(
                width: 1,
                height: 34,
                margin: const EdgeInsets.symmetric(horizontal: 16),
                color: Colors.white.withValues(alpha: .22),
              ),
              _HeaderStat(
                icon: Icons.event_available_rounded,
                value: '${store.upcoming.length}',
                label: 'قادمة',
              ),
            ],
          ),
        ],
      ),
    );
  }

  String _dayTitle(DateTime d) {
    final now = DateTime.now();
    if (DateUtils.isSameDay(d, now)) return 'مواعيد اليوم';
    if (DateUtils.isSameDay(d, now.add(const Duration(days: 1)))) {
      return 'مواعيد غداً';
    }
    const w = [
      'الاثنين', 'الثلاثاء', 'الأربعاء', 'الخميس', 'الجمعة', 'السبت', 'الأحد',
    ];
    const m = [
      'يناير', 'فبراير', 'مارس', 'أبريل', 'مايو', 'يونيو',
      'يوليو', 'أغسطس', 'سبتمبر', 'أكتوبر', 'نوفمبر', 'ديسمبر',
    ];
    return 'مواعيد ${w[(d.weekday - 1) % 7]} ${d.day} ${m[d.month - 1]}';
  }

  // ------------------------------------------------------------------ الجدول الزمني

  List<Widget> _timeline(List<Appointment> items) {
    final sorted = [...items]..sort((a, b) => a.start.compareTo(b.start));
    final widgets = <Widget>[];
    for (var i = 0; i < sorted.length; i++) {
      final a = sorted[i];
      widgets.add(
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
          child: AppointmentTile(
            appointment: a,
            onTap: () => _openDetails(a),
            onRemind: a.phone == null || a.phone!.isEmpty
                ? null
                : () => _sendReminder(a),
            onComplete: () => _completeVisit(a),
          ),
        ),
      );
    }
    return widgets;
  }

  // ------------------------------------------------------------------ أفعال

  Future<void> _addFor(DateTime day) async {
    final result = await showAppointmentForm(
      context,
      store: store,
      initialDate: day,
    );
    if (result == null) return;
    await store.add(result.appointment);
    if (mounted) {
      setState(() => _selected = result.appointment.start);
      _toast('تمت إضافة الموعد');
    }
  }

  Future<void> _openDetails(Appointment a) async {
    final action = await showPatientDetailsSheet(
      context,
      store: store,
      appointment: a,
    );
    if (!mounted || action == null) return;

    switch (action) {
      case PatientAction.edit:
        final r = await showAppointmentForm(
          context,
          store: store,
          existing: a,
        );
        if (r != null) {
          await store.update(r.appointment);
          _toast('تم تحديث الموعد');
        }
      case PatientAction.cancel:
        await store.cancel(a.id);
        _toast('أُلغي الموعد');
      case PatientAction.remove:
        await store.remove(a.id);
        _toast('حُذف الموعد');
      case PatientAction.complete:
        await _completeVisit(a);
      case PatientAction.remind:
        await _sendReminder(a);
    }
  }

  Future<void> _completeVisit(Appointment a) async {
    final res = await showPaymentSheet(
      context,
      appointment: a,
      defaultCurrency: store.currency,
      quickSyp: store.quickAmountsSyp,
      quickUsd: store.quickAmountsUsd,
    );
    if (res == null) return;
    await store.completeWithPayment(a.id, res.amount);
    if (res.amount > 0) {
      _toast(
        'تم تسجيل الزيارة — استُلم ${res.amount.toStringAsFixed(0)} '
        '${ReminderService.currencyLabel(res.currency)}',
      );
    } else {
      _toast('تم تسجيل الزيارة بدون مبلغ');
    }
  }

  Future<void> _sendReminder(Appointment a) async {
    if (a.phone == null || a.phone!.isEmpty) {
      _toast('لا يوجد رقم هاتف لهذا المريض');
      return;
    }
    final msg = ReminderService.buildMessage(
      minutesBefore: a.reminderMinutesBefore,
      appointment: a,
      clinicName: store.clinicName,
      doctorName: store.doctorName,
      clinicAddress: store.clinicAddress,
      clinicPhone: store.clinicPhone,
      footerNote: store.footerNote,
    );
    final ok = await ReminderService.sendWhatsApp(
      phone: a.phone!,
      message: msg,
    );
    if (!mounted) return;
    if (!ok) {
      await _showMessagePreview(msg);
    } else {
      _toast('فُتح واتساب مع الرسالة');
    }
  }

  Future<void> _showMessagePreview(String msg) async {
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('نص التذكير', style: TextStyle(fontSize: 16)),
        content: SingleChildScrollView(
          child: SelectableText(
            msg,
            style: const TextStyle(fontSize: 13, height: 1.7),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('إغلاق'),
          ),
        ],
      ),
    );
  }

  void _toast(String text) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(text)));
  }
}

class _HeaderStat extends StatelessWidget {
  const _HeaderStat({
    required this.icon,
    required this.value,
    required this.label,
  });

  final IconData icon;
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 18, color: Colors.white70),
        const SizedBox(width: 8),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              value,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: Colors.white,
                height: 1.1,
              ),
            ),
            Text(
              label,
              style: const TextStyle(fontSize: 10.5, color: Colors.white70),
            ),
          ],
        ),
      ],
    );
  }
}
