import 'package:flutter/material.dart';

import '../core/theme.dart';
import '../services/clinic_store.dart';
import '../services/reminder_service.dart';
import '../widgets/ui.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key, required this.store});
  final ClinicStore store;

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  late final TextEditingController _clinic;
  late final TextEditingController _doctor;
  late String _currency;
  late bool _reminder;
  late int _reminderBefore;
  late int _duration;
  late final TextEditingController _address;
  late final TextEditingController _clinicTel;
  late final TextEditingController _footer;
  late final TextEditingController _quickSyp;
  late final TextEditingController _quickUsd;

  ClinicStore get store => widget.store;

  @override
  void initState() {
    super.initState();
    _clinic = TextEditingController(text: store.clinicName);
    _doctor = TextEditingController(
        text: store.doctorName.trim() == 'د.' ? '' : store.doctorName);
    _currency = store.currency;
    _reminder = store.reminderDefault;
    _reminderBefore = store.reminderBefore;
    _duration = store.defaultDuration;
    _address = TextEditingController(text: store.clinicAddress);
    _clinicTel = TextEditingController(text: store.clinicPhone);
    _footer = TextEditingController(text: store.footerNote);
    _quickSyp =
        TextEditingController(text: store.quickAmountsSyp.join(', '));
    _quickUsd =
        TextEditingController(text: store.quickAmountsUsd.join(', '));
  }

  @override
  void dispose() {
    _clinic.dispose();
    _doctor.dispose();
    _address.dispose();
    _clinicTel.dispose();
    _footer.dispose();
    _quickSyp.dispose();
    _quickUsd.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    await store.saveSettings(
      clinic: _clinic.text.trim().isEmpty ? 'عيادتي' : _clinic.text.trim(),
      doctor: _doctor.text.trim().isEmpty ? 'د.' : _doctor.text.trim(),
      curr: _currency,
      reminder: _reminder,
      reminderBeforeMin: _reminderBefore,
      duration: _duration,
      address: _address.text.trim(),
      clinicTel: _clinicTel.text.trim(),
      footer: _footer.text.trim(),
      quickSyp: _parseAmounts(_quickSyp.text) ?? store.quickAmountsSyp,
      quickUsd: _parseAmounts(_quickUsd.text) ?? store.quickAmountsUsd,
    );
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('تم حفظ الإعدادات')),
    );
    Navigator.pop(context);
  }

  /// يقرأ «5000, 10000» → [5000, 10000] — ويعيد null إن كان فارغاً أو غير صالح
  List<int>? _parseAmounts(String raw) {
    final parts = raw
        .split(',')
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .map(int.tryParse)
        .whereType<int>()
        .where((v) => v > 0)
        .toList();
    return parts.isEmpty ? null : parts;
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('الإعدادات'),
          leading: IconButton(
            icon: const Icon(Icons.arrow_forward_rounded),
            onPressed: () => Navigator.pop(context),
          ),
        ),
        body: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          children: [
            SoftCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const _Label('اسم العيادة'),
                  TextField(
                    controller: _clinic,
                    decoration: const InputDecoration(
                      hintText: 'عيادتي',
                      prefixIcon: Icon(Icons.local_hospital_outlined,
                          color: AppColors.inkSoft),
                    ),
                  ),
                  const Gap(16),
                  const _Label('اسم الطبيب'),
                  TextField(
                    controller: _doctor,
                    decoration: const InputDecoration(
                      hintText: 'د. أحمد الشريف',
                      prefixIcon: Icon(Icons.person_outline_rounded,
                          color: AppColors.inkSoft),
                    ),
                  ),
                ],
              ),
            ),
            const Gap(14),

            // ---------- رسالة التذكير
            SoftCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(
                    children: [
                      Icon(Icons.chat_outlined,
                          size: 18, color: AppColors.primary),
                      SizedBox(width: 8),
                      Text(
                        'رسالة التذكير (واتساب)',
                        style: TextStyle(
                            fontSize: 14, fontWeight: FontWeight.w800),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'تظهر هذه البيانات داخل الرسالة المرسلة للمريض.',
                    style: TextStyle(fontSize: 11.5, color: AppColors.inkSoft),
                  ),
                  const Gap(14),
                  const _Label('عنوان العيادة'),
                  TextField(
                    controller: _address,
                    decoration: const InputDecoration(
                      hintText: 'مثال: دمشق — المزة، شارع الجلاء',
                      prefixIcon:
                          Icon(Icons.place_outlined, color: AppColors.inkSoft),
                    ),
                  ),
                  const Gap(12),
                  const _Label('هاتف العيادة'),
                  TextField(
                    controller: _clinicTel,
                    keyboardType: TextInputType.phone,
                    textDirection: TextDirection.ltr,
                    decoration: const InputDecoration(
                      hintText: '+963 11 xxx xxxx',
                      prefixIcon:
                          Icon(Icons.call_outlined, color: AppColors.inkSoft),
                    ),
                  ),
                  const Gap(12),
                  const _Label('تذييل الرسالة'),
                  TextField(
                    controller: _footer,
                    maxLines: 2,
                    decoration: const InputDecoration(
                      hintText: 'نتمنى لك دوام الصحة والعافية 💚',
                      prefixIcon: Icon(Icons.format_quote_rounded,
                          color: AppColors.inkSoft),
                    ),
                  ),
                ],
              ),
            ),
            const Gap(14),

            // ---------- المبالغ السريعة
            SoftCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(
                    children: [
                      Icon(Icons.payments_outlined,
                          size: 18, color: AppColors.primary),
                      SizedBox(width: 8),
                      Text(
                        'المبالغ السريعة',
                        style: TextStyle(
                            fontSize: 14, fontWeight: FontWeight.w800),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'أرقام مفصولة بفاصلة تظهر كأزرار داخل نافذة «تمت الزيارة».',
                    style: TextStyle(fontSize: 11.5, color: AppColors.inkSoft),
                  ),
                  const Gap(14),
                  const _Label('بالليرة السورية'),
                  TextField(
                    controller: _quickSyp,
                    keyboardType: TextInputType.number,
                    textDirection: TextDirection.ltr,
                    decoration: const InputDecoration(
                      hintText: '5000, 10000, 15000, 25000, 50000',
                      prefixIcon: Icon(Icons.format_list_numbered_rounded,
                          color: AppColors.inkSoft),
                    ),
                  ),
                  const Gap(12),
                  const _Label('بالدولار'),
                  TextField(
                    controller: _quickUsd,
                    keyboardType: TextInputType.number,
                    textDirection: TextDirection.ltr,
                    decoration: const InputDecoration(
                      hintText: '5, 10, 20, 30, 50',
                      prefixIcon: Icon(Icons.format_list_numbered_rounded,
                          color: AppColors.inkSoft),
                    ),
                  ),
                ],
              ),
            ),
            const Gap(14),

            SoftCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const _Label('العملة الافتراضية'),
                  Row(
                    children: [
                      Expanded(
                        child: _choice(
                          label: 'ليرة سورية',
                          selected: _currency == 'SYP',
                          onTap: () => setState(() => _currency = 'SYP'),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _choice(
                          label: 'دولار',
                          selected: _currency == 'USD',
                          onTap: () => setState(() => _currency = 'USD'),
                        ),
                      ),
                    ],
                  ),
                  const Gap(18),
                  const _Label('مدة الموعد الافتراضية'),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final d in const [15, 20, 30, 45, 60])
                        GestureDetector(
                          onTap: () => setState(() => _duration = d),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 16, vertical: 9),
                            decoration: BoxDecoration(
                              color: _duration == d
                                  ? AppColors.primary
                                  : AppColors.mintSoft,
                              borderRadius:
                                  BorderRadius.circular(AppRadius.pill),
                              border: Border.all(
                                color: _duration == d
                                    ? AppColors.primary
                                    : AppColors.line,
                              ),
                            ),
                            child: Text(
                              '$d د',
                              style: TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w700,
                                color: _duration == d
                                    ? Colors.white
                                    : AppColors.inkSoft,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                  const Gap(6),
                  SwitchListTile.adaptive(
                    value: _reminder,
                    onChanged: (v) => setState(() => _reminder = v),
                    contentPadding: EdgeInsets.zero,
                    activeThumbColor: AppColors.primary,
                    title: const Text(
                      'تذكير المريض افتراضياً',
                      style: TextStyle(
                          fontSize: 13.5, fontWeight: FontWeight.w700),
                    ),
                    subtitle: const Text(
                      'عند إضافة موعد جديد',
                      style:
                          TextStyle(fontSize: 11.5, color: AppColors.inkSoft),
                    ),
                  ),
                  if (_reminder) ...[
                    const Gap(4),
                    const Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: Text(
                        'إرسال التذكير قبل الموعد بـ',
                        style: TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w700,
                            color: AppColors.inkSoft),
                      ),
                    ),
                    const Gap(8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (final m in const [15, 30, 60, 120, 1440])
                          _DurChip(
                            label: m < 60
                                ? '$m د'
                                : m == 60
                                    ? 'ساعة'
                                    : m == 120
                                        ? 'ساعتان'
                                        : 'يوم',
                            selected: _reminderBefore == m,
                            onTap: () =>
                                setState(() => _reminderBefore = m),
                          ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
            const Gap(14),

            // ملخص مالي
            _FinanceCard(store: store),
            const Gap(20),

            ElevatedButton.icon(
              onPressed: _save,
              icon: const Icon(Icons.check_rounded, size: 20),
              label: const Text('حفظ الإعدادات'),
            ),
            const Gap(10),
            Center(
              child: Text(
                'ClinicTime • الإصدار 1.0.0',
                style: TextStyle(
                  fontSize: 11,
                  color: AppColors.hint,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _choice({
    required String label,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(vertical: 13),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: selected ? AppColors.mint : AppColors.mintSoft,
          borderRadius: BorderRadius.circular(13),
          border: Border.all(
            color: selected ? AppColors.primary : AppColors.line,
            width: selected ? 1.6 : 1.2,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: selected ? AppColors.primaryDark : AppColors.inkSoft,
          ),
        ),
      ),
    );
  }
}

class _FinanceCard extends StatelessWidget {
  const _FinanceCard({required this.store});
  final ClinicStore store;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final today = store.incomeBetween(
      DateTime(now.year, now.month, now.day),
      now,
    );
    final month = store.incomeBetween(DateTime(now.year, now.month, 1), now);

    return SoftCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.account_balance_wallet_rounded,
                  size: 18, color: AppColors.primary),
              const SizedBox(width: 7),
              const Text(
                'ملخص الدخل',
                style: TextStyle(fontSize: 14.5, fontWeight: FontWeight.w800),
              ),
              const Spacer(),
              Text(
                '${store.completedCountBetween(DateTime(now.year, now.month, 1), now)} زيارة هذا الشهر',
                style: const TextStyle(
                    fontSize: 11, color: AppColors.inkSoft),
              ),
            ],
          ),
          const Gap(14),
          Row(
            children: [
              Expanded(
                child: _incomeBox(
                  'اليوم',
                  store.completedCountBetween(
                      DateTime(now.year, now.month, now.day), now),
                  today,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _incomeBox(
                  'هذا الشهر',
                  store.completedCountBetween(
                      DateTime(now.year, now.month, 1), now),
                  month,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _incomeBox(String label, int count, Map<String, double> income) {
    return Container(
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: AppColors.mintSoft,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(fontSize: 11.5, color: AppColors.inkSoft),
          ),
          const SizedBox(height: 6),
          for (final entry in income.entries)
            if (entry.value > 0)
              Padding(
                padding: const EdgeInsets.only(bottom: 2),
                child: Text(
                  '${entry.value.toStringAsFixed(0)} ${ReminderService.currencyLabel(entry.key)}',
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    color: AppColors.primaryDark,
                  ),
                ),
              ),
          if (income.values.every((v) => v == 0))
            const Text(
              '—',
              style: TextStyle(fontSize: 15, color: AppColors.hint),
            ),
          const SizedBox(height: 3),
          Text(
            '$count زيارة',
            style: const TextStyle(fontSize: 10.5, color: AppColors.hint),
          ),
        ],
      ),
    );
  }
}

class _Label extends StatelessWidget {
  const _Label(this.text);
  final String text;
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Text(
          text,
          style: const TextStyle(
            fontSize: 12.5,
            fontWeight: FontWeight.w700,
            color: AppColors.inkSoft,
          ),
        ),
      );
}

class _DurChip extends StatelessWidget {
  const _DurChip({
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
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 9),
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
