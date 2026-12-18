import 'package:flutter_expenses/utils/formatting.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Formats.parseAmount', () {
    test('reads latin digits with a dot', () {
      expect(Formats.parseAmount('12.5'), 12.5);
    });

    test('reads arabic digits with the arabic decimal separator', () {
      expect(Formats.parseAmount('١٢٫٥'), 12.5);
    });

    test('ignores thousands separators and spaces', () {
      expect(Formats.parseAmount('1٬234٫50'), 1234.5);
      expect(Formats.parseAmount('1,234.50'), 1234.5);
      expect(Formats.parseAmount(' 12 '), 12);
    });

    test('rejects empty, zero, negative and non numeric input', () {
      expect(Formats.parseAmount(''), isNull);
      expect(Formats.parseAmount('0'), isNull);
      expect(Formats.parseAmount('-5'), isNull);
      expect(Formats.parseAmount('abc'), isNull);
    });
  });

  test('money uses arabic digits, arabic separators and the currency', () {
    expect(Formats.money(1234.5), '١٬٢٣٤٫٥٠ ج.م');
    expect(Formats.money(0), '٠٫٠٠ ج.م');
  });

  test('plainInput keeps a plain number for the edit field', () {
    expect(Formats.plainInput(12), '12');
    expect(Formats.plainInput(12.5), '12.50');
  });
}
