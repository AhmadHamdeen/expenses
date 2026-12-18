import 'package:material_ui/material_ui.dart';

/// رسالة تظهر عندما لا توجد أي حركات مسجلة.
class EmptyEntries extends StatelessWidget {
  const EmptyEntries({super.key});

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 36),
      child: Column(
        children: <Widget>[
          Icon(Icons.receipt_long, size: 48, color: theme.colorScheme.outline),
          const SizedBox(height: 12),
          Text(
            'لا توجد حركات بعد',
            textAlign: TextAlign.center,
            style: theme.textTheme.titleMedium,
          ),
          const SizedBox(height: 6),
          Text(
            'اضغط زر «إضافة» لتسجيل أول مصروف أو دخل.',
            textAlign: TextAlign.center,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}
