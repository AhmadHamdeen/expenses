import 'package:intl/intl.dart';

/// تنسيق الأرقام والمبالغ بالطريقة العربية.
///
/// نستخدم حزمة `intl` للفواصل والكسور العشرية، ثم نحوّل الأرقام إلى الأرقام
/// العربية (٠-٩) لأنها الأوضح في واجهة عربية.
class Formats {
  Formats._();

  /// رمز العملة المستخدم في كل الشاشات.
  static const String currency = 'ج.م';

  /// فاصلة الآلاف العربية والفاصلة العشرية العربية.
  static const String _thousands = '٬';
  static const String _decimal = '٫';

  static final NumberFormat _money = NumberFormat('#,##0.00', 'en');
  static final NumberFormat _plain = NumberFormat('#,##0', 'en');

  static const Map<String, String> _digits = <String, String>{
    '0': '٠',
    '1': '١',
    '2': '٢',
    '3': '٣',
    '4': '٤',
    '5': '٥',
    '6': '٦',
    '7': '٧',
    '8': '٨',
    '9': '٩',
  };

  /// يحوّل الأرقام اللاتينية في [value] إلى أرقام عربية.
  static String digits(String value) {
    String result = value;
    for (final MapEntry<String, String> entry in _digits.entries) {
      result = result.replaceAll(entry.key, entry.value);
    }
    return result;
  }

  /// يحوّل نصًا منسقًا إلى نص عربي: أرقام عربية وفواصل عربية.
  static String _localize(String formatted) {
    String result = digits(formatted);
    result = result.replaceAll(',', _thousands);
    result = result.replaceAll('.', _decimal);
    return result;
  }

  /// مبلغ مع رمز العملة، مثل: ١٢٣٫٤٥ ج.م
  static String money(num value) => '${_localize(_money.format(value))} $currency';

  /// مبلغ بدون كسور، لعناوين الرسم البياني.
  static String compact(num value) => _localize(_plain.format(value));

  /// نص رقمي بسيط بدون فواصل، لملء حقل الإدخال عند التعديل.
  static String plainInput(num value) {
    final String text = value.toStringAsFixed(2);
    if (text.endsWith('.00')) {
      return text.substring(0, text.length - 3);
    }
    return text;
  }

  /// يقرأ مبلغًا كتبه المستخدم.
  ///
  /// يقبل الأرقام العربية واللاتينية، والفاصلة العربية (٫) والنقطة (.)،
  /// ويتجاهل فواصل الآلاف والمسافات. يعيد `null` إذا لم يكن المدخل رقمًا
  /// موجبًا.
  static double? parseAmount(String input) {
    String text = input.trim();
    if (text.isEmpty) {
      return null;
    }
    text = text.replaceAll('٬', '').replaceAll(',', '').replaceAll(' ', '');
    text = text.replaceAll('٫', '.');

    final StringBuffer buffer = StringBuffer();
    for (final int rune in text.runes) {
      if (rune >= 0x0660 && rune <= 0x0669) {
        // الأرقام العربية المشرقية ٠-٩
        buffer.writeCharCode(rune - 0x0660 + 0x30);
      } else if (rune >= 0x06F0 && rune <= 0x06F9) {
        // الأرقام الفارسية ۰-۹
        buffer.writeCharCode(rune - 0x06F0 + 0x30);
      } else {
        buffer.writeCharCode(rune);
      }
    }

    final double? value = double.tryParse(buffer.toString());
    if (value == null || value <= 0 || value.isInfinite) {
      return null;
    }
    return value;
  }
}
