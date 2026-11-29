import 'package:flutter/material.dart';

import '../core/theme.dart';
import '../models/appointment.dart';
import '../services/clinic_store.dart';
import '../services/reminder_service.dart';
import '../widgets/ui.dart';

enum PatientAction { edit, complete, remind, cancel, remove }

/// لوحة تفاصيل المريض مع كل الإجراءات
Future<PatientAction?> showPatientDetailsSheet(
  BuildContext context, {
  required ClinicStore store,
  required Appointment appointment,
}) {
  return showModalBottomSheet<PatientAction>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (_) => _PatientDetailsSheet(
      store: store,
      appointment: appointment,
    ),
  );
}

class _PatientDetailsSheet extends StatelessWidget {
  const _PatientDetailsSheet({
    required this.store,
    required this.appointment,
  });

  final ClinicStore store;
  final Appointment appointment;

  String _dateTime(DateTime d) {
    const m = [
      'يناير', 'فبراير', 'مارس', 'أبريل', 'مايو', 'يونيو',
      'يوليو', 'أغسطس', 'سبتمبر', 'أكتوبر', 'نوفمبر', 'ديسمبر',
    ];
    const w = [
      'الاثنين', 'الثلاثاء', 'الأربعاء', 'الخميس', 'الجمعة', 'السبت', 'الأحد',
    ];
    final h = d.hour % 12 == 0 ? 12 : d.hour % 12;
    final min = d.minute.toString().padLeft(2, '0');
    return '${w[(d.weekday - 1) % 7]} ${d.day} ${m[d.month - 1]} — '
        '$h:$min ${d.hour < 12 ? 'صباحاً' : 'مساءً'}';
  }

  @override
  Widget build(BuildContext context) {
    final a = appointment;
    final isFinished =
        a.status == AppointmentStatus.completed || a.isCancelled;

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 26),
      child: Column(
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

          // رأس المريض
          Row(
            children: [
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: AppColors.mint,
                  shape: BoxShape.circle,
                ),
                alignment: Alignment.center,
                child: Text(
                  a.patientName.trim().isEmpty
                      ? '؟'
                      : a.patientName.trim().characters.take(1).toString(),
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w800,
                    color: AppColors.primaryDark,
                  ),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      a.patientName,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 3),
                    StatusChip(
                      label: a.status.label,
                      color: a.status.color,
                      softColor: a.status.softColor,
                    ),
                  ],
                ),
              ),
            ],
          ),
          const Gap(20),

          // التفاصيل
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.mintSoft,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.line),
            ),
            child: Column(
              children: [
                _DetailRow(
                  icon: Icons.calendar_month_rounded,
                  label: 'الموعد',
                  value: _dateTime(a.start),
                ),
                const SizedBox(height: 11),
                _DetailRow(
                  icon: Icons.timelapse_rounded,
                  label: 'المدة',
                  value: '${a.durationMinutes} دقيقة',
                ),
                if (a.phone != null && a.phone!.isNotEmpty) ...[
                  const SizedBox(height: 11),
                  _DetailRow(
                    icon: Icons.phone_rounded,
                    label: 'الهاتف',
                    value: a.phone!,
                    ltr: true,
                  ),
                ],
                if (a.note != null && a.note!.isNotEmpty) ...[
                  const SizedBox(height: 11),
                  _DetailRow(
                    icon: Icons.notes_rounded,
                    label: 'ملاحظة',
                    value: a.note!,
                  ),
                ],
                if (a.isCompleted) ...[
                  const SizedBox(height: 11),
                  _DetailRow(
                    icon: Icons.payments_rounded,
                    label: 'المبلغ المستلم',
                    value:
                        '${a.paidAmount.toStringAsFixed(0)} ${ReminderService.currencyLabel(a.currency)}',
                  ),
                ],
              ],
            ),
          ),
          const Gap(20),

          // الإجراءات
          if (!isFinished) ...[
            ElevatedButton.icon(
              onPressed: () =>
                  Navigator.pop(context, PatientAction.complete),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.success,
              ),
              icon: const Icon(Icons.check_circle_outline_rounded, size: 20),
              label: const Text('تمت الزيارة — تسجيل المبلغ'),
            ),
            const Gap(10),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => Navigator.pop(context, PatientAction.edit),
                    icon: const Icon(Icons.edit_rounded, size: 18),
                    label: const Text('تعديل'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: a.phone == null || a.phone!.isEmpty
                        ? null
                        : () => Navigator.pop(context, PatientAction.remind),
                    icon: const Icon(Icons.chat_bubble_outline_rounded,
                        size: 18),
                    label: const Text('تذكير'),
                  ),
                ),
              ],
            ),
            const Gap(10),
            OutlinedButton.icon(
              onPressed: () => Navigator.pop(context, PatientAction.cancel),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.danger,
                side: const BorderSide(color: AppColors.dangerSoft, width: 1.4),
              ),
              icon: const Icon(Icons.cancel_outlined, size: 18),
              label: const Text('إلغاء الموعد'),
            ),
          ] else ...[
            OutlinedButton.icon(
              onPressed: () => Navigator.pop(context, PatientAction.edit),
              icon: const Icon(Icons.edit_rounded, size: 18),
              label: const Text('تعديل الموعد'),
            ),
            const Gap(10),
            OutlinedButton.icon(
              onPressed: () => Navigator.pop(context, PatientAction.remove),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.danger,
                side: const BorderSide(color: AppColors.dangerSoft, width: 1.4),
              ),
              icon: const Icon(Icons.delete_outline_rounded, size: 18),
              label: const Text('حذف نهائي'),
            ),
          ],
          const Gap(8),
          Center(
            child: TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('إغلاق',
                  style: TextStyle(color: AppColors.inkSoft, fontSize: 13)),
            ),
          ),
        ],
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({
    required this.icon,
    required this.label,
    required this.value,
    this.ltr = false,
  });

  final IconData icon;
  final String label;
  final String value;
  final bool ltr;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 16, color: AppColors.primary),
        const SizedBox(width: 8),
        SizedBox(
          width: 78,
          child: Text(
            label,
            style: const TextStyle(
              fontSize: 12.5,
              color: AppColors.inkSoft,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        Expanded(
          child: Text(
            value,
            textDirection: ltr ? TextDirection.ltr : TextDirection.rtl,
            textAlign: ltr ? TextAlign.right : TextAlign.start,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: AppColors.ink,
              height: 1.5,
            ),
          ),
        ),
      ],
    );
  }
}
