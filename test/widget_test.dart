import 'package:flutter_expenses/main.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
  });

  testWidgets('the app boots in Arabic and right to left',
      (WidgetTester tester) async {
    await tester.pumpWidget(const ExpensesApp());
    // إطار أول ثم مهلة قصيرة حتى ينتهي تحميل الحركات من التخزين.
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));

    expect(find.text('مصروفاتي'), findsOneWidget);

    final BuildContext context = tester.element(find.text('مصروفاتي'));
    expect(Directionality.of(context), TextDirection.rtl);
    expect(tester.takeException(), isNull);
  });
}
