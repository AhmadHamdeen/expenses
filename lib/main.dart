import 'package:material_ui/material_ui.dart';

import 'screens/home_screen.dart';

void main() {
  runApp(const ExpensesApp());
}

/// تطبيق «مصروفاتي»: واجهة عربية من اليمين إلى اليسار، وتخزين محلي فقط.
class ExpensesApp extends StatelessWidget {
  const ExpensesApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'مصروفاتي',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorSchemeSeed: const Color(0xFF1F6F5C),
        scaffoldBackgroundColor: const Color(0xFFF6F7F9),
      ),
      locale: const Locale('ar'),
      supportedLocales: const <Locale>[Locale('ar')],
      // تعريب عناصر Material (الأزرار، منتقي التاريخ، ...) ودعم RTL.
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      builder: (BuildContext context, Widget? child) {
        return Directionality(
          textDirection: TextDirection.rtl,
          child: child ?? const SizedBox.shrink(),
        );
      },
      home: const HomeScreen(),
    );
  }
}
