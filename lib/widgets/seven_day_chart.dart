import 'package:material_ui/material_ui.dart';

import '../models/stats.dart';
import '../utils/dates.dart';
import '../utils/formatting.dart';

/// رسم أعمدة بسيط لمصروفات آخر سبعة أيام.
///
/// مرسوم بمكوّنات Flutter فقط (Row و Column و Container)، بدون أي حزمة رسم.
class SevenDayChart extends StatelessWidget {
  const SevenDayChart({super.key, required this.days});

  /// الأيام من الأقدم إلى الأحدث.
  final List<DayTotal> days;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final DateTime today = Dates.today();

    double weekTotal = 0;
    double maxExpense = 0;
    for (final DayTotal day in days) {
      weekTotal += day.expense;
      if (day.expense > maxExpense) {
        maxExpense = day.expense;
      }
    }

    return Container(
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 10),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: theme.colorScheme.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Expanded(
                child: Text(
                  'مصروفات آخر ٧ أيام',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                Formats.money(weekTotal),
                style: theme.textTheme.labelMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          SizedBox(
            height: 150,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                for (final DayTotal day in days)
                  Expanded(
                    child: _ChartBar(
                      day: day,
                      maxExpense: maxExpense,
                      isToday: Dates.isSameDay(day.day, today),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// عمود واحد في الرسم.
class _ChartBar extends StatelessWidget {
  const _ChartBar({
    required this.day,
    required this.maxExpense,
    required this.isToday,
  });

  final DayTotal day;
  final double maxExpense;
  final bool isToday;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);

    double ratio = 0;
    if (maxExpense > 0) {
      ratio = day.expense / maxExpense;
      if (ratio > 1) {
        ratio = 1;
      }
    }
    final double factor = ratio <= 0 ? 0.04 : ratio;

    final Color barColor = isToday
        ? theme.colorScheme.primary
        : theme.colorScheme.primary.withValues(alpha: 0.45);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 3),
      child: Column(
        children: <Widget>[
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              Formats.compact(day.expense),
              maxLines: 1,
              style: theme.textTheme.labelSmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          const SizedBox(height: 4),
          Expanded(
            child: LayoutBuilder(
              builder: (BuildContext context, BoxConstraints constraints) {
                final double barHeight = constraints.maxHeight * factor;
                return Align(
                  alignment: Alignment.bottomCenter,
                  child: Container(
                    width: constraints.maxWidth * 0.55,
                    height: barHeight,
                    decoration: BoxDecoration(
                      color: barColor,
                      borderRadius: BorderRadius.circular(6),
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 6),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              isToday ? 'اليوم' : Dates.weekdayShort(day.day),
              maxLines: 1,
              style: theme.textTheme.labelSmall?.copyWith(
                color: isToday
                    ? theme.colorScheme.primary
                    : theme.colorScheme.onSurfaceVariant,
                fontWeight: isToday ? FontWeight.bold : FontWeight.normal,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
