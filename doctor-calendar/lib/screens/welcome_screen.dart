import 'package:flutter/material.dart';

import '../core/theme.dart';
import '../services/clinic_store.dart';
import '../widgets/ui.dart';

/// شاشة ترحيب أولى — إعداد سريع (اسم العيادة + العملة)
class WelcomeScreen extends StatefulWidget {
  const WelcomeScreen({super.key, required this.store, this.onDone});
  final ClinicStore store;
  final VoidCallback? onDone;

  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen> {
  final _clinic = TextEditingController();
  final _doctor = TextEditingController();
  String _currency = 'SYP';

  @override
  void dispose() {
    _clinic.dispose();
    _doctor.dispose();
    super.dispose();
  }

  Future<void> _start() async {
    await widget.store.saveSettings(
      clinic: _clinic.text.trim().isEmpty ? 'عيادتي' : _clinic.text.trim(),
      doctor: _doctor.text.trim().isEmpty ? 'د.' : _doctor.text.trim(),
      curr: _currency,
      isOnboarded: true,
    );
    if (!mounted) return;
    widget.onDone?.call();
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        body: Container(
          decoration: const BoxDecoration(gradient: AppColors.heroGradient),
          child: SafeArea(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(24, 40, 24, 28),
              children: [
                Center(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(26),
                    child: Image.asset(
                      'assets/images/logo.png',
                      width: 96,
                      height: 96,
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
                const Gap(22),
                const Center(
                  child: Text(
                    'ClinicTime',
                    style: TextStyle(
                      fontSize: 30,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                      letterSpacing: .3,
                    ),
                  ),
                ),
                const Gap(6),
                Center(
                  child: Text(
                    'رزنامة مواعيدك — بسيطة وأنيقة',
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.white.withValues(alpha: .88),
                    ),
                  ),
                ),
                const Gap(32),
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(24),
                    boxShadow: AppShadows.raised,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'لنبدأ بإعداد سريع',
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const Gap(4),
                      const Text(
                        'يمكنك تغيير هذه البيانات لاحقاً من الإعدادات',
                        style: TextStyle(
                          fontSize: 12,
                          color: AppColors.inkSoft,
                        ),
                      ),
                      const Gap(20),
                      const Text(
                        'اسم العيادة',
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w700,
                          color: AppColors.inkSoft,
                        ),
                      ),
                      const SizedBox(height: 8),
                      TextField(
                        controller: _clinic,
                        decoration: const InputDecoration(
                          hintText: 'عيادتي',
                          prefixIcon: Icon(Icons.local_hospital_outlined,
                              color: AppColors.inkSoft),
                        ),
                      ),
                      const Gap(16),
                      const Text(
                        'اسم الطبيب',
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w700,
                          color: AppColors.inkSoft,
                        ),
                      ),
                      const SizedBox(height: 8),
                      TextField(
                        controller: _doctor,
                        decoration: const InputDecoration(
                          hintText: 'د. أحمد الشريف',
                          prefixIcon: Icon(Icons.person_outline_rounded,
                              color: AppColors.inkSoft),
                        ),
                      ),
                      const Gap(18),
                      const Text(
                        'العملة',
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w700,
                          color: AppColors.inkSoft,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Expanded(
                            child: _CurrBtn(
                              label: 'ليرة سورية',
                              selected: _currency == 'SYP',
                              onTap: () => setState(() => _currency = 'SYP'),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: _CurrBtn(
                              label: 'دولار',
                              selected: _currency == 'USD',
                              onTap: () => setState(() => _currency = 'USD'),
                            ),
                          ),
                        ],
                      ),
                      const Gap(22),
                      ElevatedButton.icon(
                        onPressed: _start,
                        icon: const Icon(Icons.arrow_back_rounded, size: 20),
                        label: const Text('ابدأ الاستخدام'),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _CurrBtn extends StatelessWidget {
  const _CurrBtn({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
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
