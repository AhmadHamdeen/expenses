import 'package:material_ui/material_ui.dart';

import '../utils/dates.dart';
import '../utils/formatting.dart';

/// عنوان يوم في قائمة الحركات، مع مجموع مصروفات ذلك اليوم.
class DayHeader extends StatelessWidget {
  const DayHeader({super.key, required this.day, required this.expense});

  final DateTime day;
  final double expense;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(top: 14, bottom: 6),
      child: Row(
        children: <Widget>[
          Expanded(
            child: Text(
              Dates.relativeLabel(day),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Text(
            'مصروف ${Formats.money(expense)}',
            style: theme.textTheme.labelMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}
