import 'entry.dart';

/// فئات الحركات المتاحة في التطبيق.
class Categories {
  Categories._();

  /// فئات المصروفات.
  static const List<String> expense = <String>[
    'طعام',
    'مواصلات',
    'فواتير',
    'تسوق',
    'صحة',
    'ترفيه',
    'تعليم',
    'أخرى',
  ];

  /// فئات الدخل.
  static const List<String> income = <String>[
    'راتب',
    'عمل حر',
    'هدية',
    'أخرى',
  ];

  /// الفئات المناسبة لنوع الحركة.
  static List<String> forType(EntryType type) =>
      type == EntryType.expense ? expense : income;
}
