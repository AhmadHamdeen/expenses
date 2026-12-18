import 'formatting.dart';

/// أدوات مساعدة للتعامل مع التواريخ، بدون أي مكتبات خارجية.
class Dates {
  Dates._();

  static const List<String> _months = <String>[
    'يناير',
    'فبراير',
    'مارس',
    'أبريل',
    'مايو',
    'يونيو',
    'يوليو',
    'أغسطس',
    'سبتمبر',
    'أكتوبر',
    'نوفمبر',
    'ديسمبر',
  ];

  static const List<String> _weekdays = <String>[
    'الاثنين',
    'الثلاثاء',
    'الأربعاء',
    'الخميس',
    'الجمعة',
    'السبت',
    'الأحد',
  ];

  static const List<String> _weekdaysShort = <String>[
    'اثنين',
    'ثلاثاء',
    'أربعاء',
    'خميس',
    'جمعة',
    'سبت',
    'أحد',
  ];

  /// بداية اليوم نفسه بدون وقت.
  static DateTime dayOf(DateTime date) =>
      DateTime(date.year, date.month, date.day);

  /// اليوم الحالي بدون وقت.
  static DateTime today() => dayOf(DateTime.now());

  /// مفتاح اليوم بصيغة `yyyy-MM-dd`، يُستخدم للتخزين والتجميع.
  static String dayKey(DateTime date) {
    final String month = date.month.toString().padLeft(2, '0');
    final String day = date.day.toString().padLeft(2, '0');
    return '${date.year}-$month-$day';
  }

  /// يحوّل مفتاح اليوم إلى تاريخ.
  static DateTime parseDayKey(String key) => DateTime.parse(key);

  /// أول يوم في شهر [date].
  static DateTime firstDayOfMonth(DateTime date) =>
      DateTime(date.year, date.month, 1);

  /// آخر يوم في شهر [date].
  static DateTime lastDayOfMonth(DateTime date) =>
      DateTime(date.year, date.month + 1, 0);

  /// هل التاريخان في اليوم نفسه؟
  static bool isSameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  /// اسم اليوم، مثل: الخميس.
  static String weekdayName(DateTime date) => _weekdays[date.weekday - 1];

  /// اسم اليوم مختصرًا، لرسم الأعمدة.
  static String weekdayShort(DateTime date) => _weekdaysShort[date.weekday - 1];

  /// اسم الشهر، مثل: ديسمبر.
  static String monthName(DateTime date) => _months[date.month - 1];

  /// تاريخ مختصر بأرقام عربية، مثل: ١٨ ديسمبر ٢٠٢٦
  static String shortDate(DateTime date) =>
      '${Formats.digits(date.day.toString())} ${monthName(date)} ${Formats.digits(date.year.toString())}';

  /// تاريخ كامل بأرقام عربية، مثل: الخميس ١٨ ديسمبر ٢٠٢٦
  static String fullDate(DateTime date) =>
      '${weekdayName(date)} ${shortDate(date)}';

  /// تسمية لطيفة لليوم: اليوم، أمس، أو التاريخ الكامل.
  static String relativeLabel(DateTime date, {DateTime? reference}) {
    final DateTime day = dayOf(date);
    final DateTime base = dayOf(reference ?? DateTime.now());
    if (isSameDay(day, base)) {
      return 'اليوم';
    }
    if (isSameDay(day, DateTime(base.year, base.month, base.day - 1))) {
      return 'أمس';
    }
    return fullDate(day);
  }
}
