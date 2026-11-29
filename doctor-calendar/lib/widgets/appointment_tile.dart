import 'package:flutter/material.dart';

import '../core/theme.dart';
import '../models/appointment.dart';
import '../services/reminder_service.dart';
import 'ui.dart';

/// بطاقة موعد واحدة — أنيقة وواضحة
class AppointmentTile extends StatelessWidget {
  const AppointmentTile({
    super.key,
    required this.appointment,
    required this.onTap,
    this.onRemind,
    this.onComplete,
  });

  final Appointment appointment;
  final VoidCallback onTap;
  final VoidCallback? onRemind;
  final VoidCallback? onComplete;

  String get _time {
    final s = appointment.start;
    final e = appointment.end;
    String f(DateTime d) {
      final h = d.hour % 12 == 0 ? 12 : d.hour % 12;
      final m = d.minute.toString().padLeft(2, '0');
      return '$h:$m';
    }

    return '${f(s)} — ${f(e)} ${s.hour < 12 ? 'ص' : 'م'}';
  }

  @override
  Widget build(BuildContext context) {
    final a = appointment;
    final isCancelled = a.isCancelled;
    final isCompleted = a.isCompleted;

    return Opacity(
      opacity: isCancelled ? .62 : 1,
      child: SoftCard(
        onTap: onTap,
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // شريط الوقت
                Container(
                  width: 66,
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  decoration: BoxDecoration(
                    gradient:
                        isCancelled ? null : AppColors.heroGradient,
                    color: isCancelled ? const Color(0xFFEFF3F3) : null,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Column(
                    children: [
                      Text(
                        _time.split(' — ').first,
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w800,
                          color:
                              isCancelled ? AppColors.hint : Colors.white,
                        ),
                      ),
                      const SizedBox(height: 1),
                      Text(
                        _time.contains('ص') ? 'صباحاً' : 'مساءً',
                        style: TextStyle(
                          fontSize: 9.5,
                          color: isCancelled
                              ? AppColors.hint
                              : Colors.white70,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              a.patientName,
                              style: TextStyle(
                                fontSize: 15.5,
                                fontWeight: FontWeight.w800,
                                color: AppColors.ink,
                                decoration: isCancelled
                                    ? TextDecoration.lineThrough
                                    : null,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          StatusChip(
                            label: a.status.label,
                            color: a.status.color,
                            softColor: a.status.softColor,
                            icon: isCompleted
                                ? Icons.check_circle_rounded
                                : isCancelled
                                    ? Icons.cancel_rounded
                                    : Icons.event_available_rounded,
                          ),
                        ],
                      ),
                      const SizedBox(height: 5),
                      Row(
                        children: [
                          const Icon(Icons.schedule,
                              size: 13, color: AppColors.hint),
                          const SizedBox(width: 4),
                          Text(
                            _time,
                            style: const TextStyle(
                              fontSize: 12,
                              color: AppColors.inkSoft,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(width: 10),
                          if (a.phone != null && a.phone!.isNotEmpty) ...[
                            const Icon(Icons.phone,
                                size: 12, color: AppColors.hint),
                            const SizedBox(width: 3),
                            Flexible(
                              child: Text(
                                a.phone!,
                                style: const TextStyle(
                                  fontSize: 11.5,
                                  color: AppColors.inkSoft,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                textDirection: TextDirection.ltr,
                              ),
                            ),
                          ],
                        ],
                      ),
                      if (a.note != null && a.note!.isNotEmpty) ...[
                        const SizedBox(height: 6),
                        Text(
                          a.note!,
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppColors.inkSoft,
                            height: 1.4,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                      if (isCompleted) ...[
                        const SizedBox(height: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 9, vertical: 4),
                          decoration: BoxDecoration(
                            color: AppColors.successSoft,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            'استُلم: ${a.paidAmount.toStringAsFixed(0)} ${ReminderService.currencyLabel(a.currency)}',
                            style: const TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w700,
                              color: AppColors.success,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
            if (!isCancelled && !isCompleted) ...[
              const SizedBox(height: 11),
              Row(
                children: [
                  if (a.reminderEnabled && onRemind != null)
                    _MiniButton(
                      icon: Icons.chat_rounded,
                      label: 'تذكير',
                      color: AppColors.info,
                      bg: AppColors.infoSoft,
                      onTap: onRemind!,
                    ),
                  if (onComplete != null) ...[
                    const SizedBox(width: 8),
                    _MiniButton(
                      icon: Icons.payments_rounded,
                      label: 'تمت الزيارة',
                      color: AppColors.success,
                      bg: AppColors.successSoft,
                      onTap: onComplete!,
                    ),
                  ],
                  const Spacer(),
                  Text(
                    'تعديل',
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: AppColors.primary,
                    ),
                  ),
                  const Icon(Icons.chevron_left_rounded,
                      size: 17, color: AppColors.primary),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _MiniButton extends StatelessWidget {
  const _MiniButton({
    required this.icon,
    required this.label,
    required this.color,
    required this.bg,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final Color color;
  final Color bg;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: bg,
      borderRadius: BorderRadius.circular(AppRadius.pill),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppRadius.pill),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 14, color: color),
              const SizedBox(width: 5),
              Text(
                label,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: color,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
