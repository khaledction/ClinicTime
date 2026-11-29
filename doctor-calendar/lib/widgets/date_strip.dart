import 'package:flutter/material.dart';

import '../core/ar_date.dart';
import '../core/theme.dart';

/// شريط أفقي لاختيار اليوم — بطاقات أنيقة
class DateStrip extends StatefulWidget {
  const DateStrip({
    super.key,
    required this.selected,
    required this.onSelect,
    required this.countFor,
    this.daysBefore = 7,
    this.daysAfter = 21,
  });

  final DateTime selected;
  final ValueChanged<DateTime> onSelect;

  /// يعيد عدد المواعيد في يوم معيّن (لعرض نقطة تحته)
  final int Function(DateTime day) countFor;

  final int daysBefore;
  final int daysAfter;

  @override
  State<DateStrip> createState() => _DateStripState();
}

class _DateStripState extends State<DateStrip> {
  late final ScrollController _controller;

  @override
  void initState() {
    super.initState();
    // نبدأ قريباً من اليوم المختار
    _controller = ScrollController(initialScrollOffset: widget.daysBefore * 66.0);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final start = DateTime.now().subtract(Duration(days: widget.daysBefore));
    final total = widget.daysBefore + widget.daysAfter + 1;
    final weekNames = ['إث', 'ثل', 'أر', 'خم', 'جم', 'سب', 'أح'];

    return SizedBox(
      height: 92,
      child: ListView.separated(
        controller: _controller,
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: total,
        separatorBuilder: (_, __) => const SizedBox(width: 9),
        itemBuilder: (context, i) {
          final day = DateTime(start.year, start.month, start.day + i);
          final isSelected = DateUtils.isSameDay(day, widget.selected);
          final isToday = DateUtils.isSameDay(day, DateTime.now());
          final count = widget.countFor(day);

          return GestureDetector(
            onTap: () => widget.onSelect(day),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 220),
              curve: Curves.easeOutCubic,
              width: 57,
              padding: const EdgeInsets.symmetric(vertical: 9),
              decoration: BoxDecoration(
                gradient: isSelected ? AppColors.heroGradient : null,
                color: isSelected ? null : AppColors.card,
                borderRadius: BorderRadius.circular(17),
                boxShadow: isSelected ? AppShadows.raised : AppShadows.soft,
                border: isToday && !isSelected
                    ? Border.all(color: AppColors.primary, width: 1.4)
                    : null,
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    weekNames[day.weekday - 1],
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: isSelected ? Colors.white70 : AppColors.hint,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    '${day.day}',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                      color: isSelected ? Colors.white : AppColors.ink,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      if (count > 0)
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 5, vertical: 1),
                          decoration: BoxDecoration(
                            color: isSelected
                                ? Colors.white.withValues(alpha: .25)
                                : AppColors.mint,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            '$count',
                            style: TextStyle(
                              fontSize: 9.5,
                              fontWeight: FontWeight.w800,
                              color: isSelected
                                  ? Colors.white
                                  : AppColors.primaryDark,
                            ),
                          ),
                        )
                      else
                        Text(
                          arMonthShort(day),
                          style: TextStyle(
                            fontSize: 9,
                            color: isSelected
                                ? Colors.white60
                                : AppColors.hint,
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
