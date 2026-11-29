import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/theme.dart';
import '../models/appointment.dart';
import '../services/reminder_service.dart';
import '../widgets/ui.dart';

class PaymentResult {
  const PaymentResult({required this.amount, required this.currency});
  final double amount;
  final String currency;
}

/// لوحة "تمت الزيارة" — إدخال المبلغ المستلم
Future<PaymentResult?> showPaymentSheet(
  BuildContext context, {
  required Appointment appointment,
  required String defaultCurrency,
  List<int> quickSyp = const [5000, 10000, 15000, 25000, 50000],
  List<int> quickUsd = const [5, 10, 20, 30, 50],
}) {
  return showModalBottomSheet<PaymentResult>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (_) => _PaymentSheet(
      appointment: appointment,
      defaultCurrency: defaultCurrency,
      quickSyp: quickSyp,
      quickUsd: quickUsd,
    ),
  );
}

class _PaymentSheet extends StatefulWidget {
  const _PaymentSheet({
    required this.appointment,
    required this.defaultCurrency,
    required this.quickSyp,
    required this.quickUsd,
  });

  final Appointment appointment;
  final String defaultCurrency;
  final List<int> quickSyp;
  final List<int> quickUsd;

  @override
  State<_PaymentSheet> createState() => _PaymentSheetState();
}

class _PaymentSheetState extends State<_PaymentSheet> {
  late final TextEditingController _amount;
  late String _currency;

  @override
  void initState() {
    super.initState();
    _currency = widget.defaultCurrency;
    final paid = widget.appointment.paidAmount;
    _amount = TextEditingController(
      text: paid > 0 ? paid.toStringAsFixed(0) : '',
    );
  }

  @override
  void dispose() {
    _amount.dispose();
    super.dispose();
  }

  double get _value {
    final v = double.tryParse(_amount.text.trim()) ?? 0;
    return v < 0 ? 0 : v;
  }

  void _quick(double v) {
    setState(() => _amount.text = v.toStringAsFixed(0));
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Padding(
      padding: EdgeInsets.only(bottom: bottomInset),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(22, 12, 22, 26),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 42,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.line,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const Gap(20),
            Center(
              child: Container(
                width: 64,
                height: 64,
                decoration: const BoxDecoration(
                  color: AppColors.successSoft,
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.check_circle_rounded,
                    color: AppColors.success, size: 34),
              ),
            ),
            const Gap(14),
            const Center(
              child: Text(
                'تمت الزيارة',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
              ),
            ),
            const Gap(5),
            Center(
              child: Text(
                widget.appointment.patientName,
                style: const TextStyle(
                    fontSize: 13.5, color: AppColors.inkSoft),
              ),
            ),
            const Gap(24),

            // العملة
            Row(
              children: [
                Expanded(
                  child: _CurrencyTile(
                    label: 'ليرة سورية',
                    symbol: 'ل.س',
                    code: 'SYP',
                    selected: _currency == 'SYP',
                    onTap: () => setState(() => _currency = 'SYP'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _CurrencyTile(
                    label: 'دولار',
                    symbol: r'$',
                    code: 'USD',
                    selected: _currency == 'USD',
                    onTap: () => setState(() => _currency = 'USD'),
                  ),
                ),
              ],
            ),
            const Gap(18),

            // المبلغ
            const Text(
              'المبلغ المستلم',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: AppColors.inkSoft,
              ),
            ),
            const Gap(10),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 6),
              decoration: BoxDecoration(
                color: AppColors.mintSoft,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.line),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _amount,
                      keyboardType:
                          const TextInputType.numberWithOptions(decimal: true),
                      textAlign: TextAlign.center,
                      textDirection: TextDirection.ltr,
                      style: const TextStyle(
                        fontSize: 32,
                        fontWeight: FontWeight.w800,
                        color: AppColors.ink,
                      ),
                      inputFormatters: [
                        FilteringTextInputFormatter.allow(RegExp(r'[0-9.]')),
                      ],
                      decoration: const InputDecoration(
                        hintText: '0',
                        hintStyle: TextStyle(
                          fontSize: 32,
                          fontWeight: FontWeight.w800,
                          color: AppColors.hint,
                        ),
                        border: InputBorder.none,
                        enabledBorder: InputBorder.none,
                        focusedBorder: InputBorder.none,
                        filled: false,
                        contentPadding: EdgeInsets.zero,
                      ),
                      onChanged: (_) => setState(() {}),
                    ),
                  ),
                  Text(
                    ReminderService.currencyLabel(_currency),
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: AppColors.inkSoft,
                    ),
                  ),
                ],
              ),
            ),
            const Gap(12),

            // مبالغ سريعة
            Wrap(
              alignment: WrapAlignment.center,
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final v in _currency == 'SYP'
                    ? widget.quickSyp
                    : widget.quickUsd)
                  GestureDetector(
                    onTap: () => _quick(v.toDouble()),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 8),
                      decoration: BoxDecoration(
                        color: AppColors.card,
                        borderRadius: BorderRadius.circular(AppRadius.pill),
                        border: Border.all(color: AppColors.line),
                      ),
                      child: Text(
                        '$v',
                        style: const TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w700,
                          color: AppColors.inkSoft,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            const Gap(8),
            TextButton(
              onPressed: () => _quick(0),
              child: const Text('لم يُدفع شيء (0)',
                  style: TextStyle(fontSize: 12, color: AppColors.hint)),
            ),
            const Gap(10),

            ElevatedButton.icon(
              onPressed: _value < 0
                  ? null
                  : () => Navigator.pop(
                        context,
                        PaymentResult(amount: _value, currency: _currency),
                      ),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.success,
                minimumSize: const Size.fromHeight(54),
              ),
              icon: const Icon(Icons.check_rounded, size: 21),
              label: Text(
                _value > 0
                    ? 'تأكيد — استُلم ${_value.toStringAsFixed(0)} ${ReminderService.currencyLabel(_currency)}'
                    : 'تأكيد بدون مبلغ',
              ),
            ),
            const Gap(6),
            Center(
              child: TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('إلغاء',
                    style: TextStyle(color: AppColors.inkSoft, fontSize: 13)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CurrencyTile extends StatelessWidget {
  const _CurrencyTile({
    required this.label,
    required this.symbol,
    required this.code,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final String symbol;
  final String code;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(vertical: 13),
        decoration: BoxDecoration(
          gradient: selected ? AppColors.heroGradient : null,
          color: selected ? null : AppColors.card,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: selected ? AppColors.primary : AppColors.line,
            width: 1.4,
          ),
        ),
        child: Column(
          children: [
            Text(
              symbol,
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w800,
                color: selected ? Colors.white : AppColors.ink,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w600,
                color: selected ? Colors.white70 : AppColors.inkSoft,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
