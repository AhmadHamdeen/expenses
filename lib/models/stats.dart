import '../utils/dates.dart';
import 'entry.dart';

/// إجماليات الشاشة الرئيسية.
class Totals {
  const Totals({
    required this.todayExpense,
    required this.monthExpense,
    required this.monthIncome,
  });

  /// يحسب الإجماليات من كل الحركات بالنسبة إلى تاريخ [now].
  factory Totals.fromEntries(List<Entry> entries, DateTime now) {
    final DateTime today = Dates.dayOf(now);
    final DateTime monthStart = Dates.firstDayOfMonth(today);
    final DateTime monthEnd = Dates.lastDayOfMonth(today);

    double todayExpense = 0;
    double monthExpense = 0;
    double monthIncome = 0;

    for (final Entry entry in entries) {
      final DateTime day = Dates.dayOf(entry.date);
      if (entry.isExpense && Dates.isSameDay(day, today)) {
        todayExpense += entry.amount;
      }
      if (day.isBefore(monthStart) || day.isAfter(monthEnd)) {
        continue;
      }
      if (entry.isExpense) {
        monthExpense += entry.amount;
      } else {
        monthIncome += entry.amount;
      }
    }

    return Totals(
      todayExpense: todayExpense,
      monthExpense: monthExpense,
      monthIncome: monthIncome,
    );
  }

  /// مجموع مصروفات اليوم.
  final double todayExpense;

  /// مجموع مصروفات الشهر الحالي.
  final double monthExpense;

  /// مجموع دخل الشهر الحالي.
  final double monthIncome;

  /// رصيد الشهر: الدخل ناقص المصروفات.
  double get balance => monthIncome - monthExpense;
}

/// مجموع يوم واحد، يُستخدم في رسم آخر سبعة أيام.
class DayTotal {
  const DayTotal({
    required this.day,
    required this.expense,
    required this.income,
  });

  final DateTime day;
  final double expense;
  final double income;
}

/// آخر سبعة أيام (الأقدم أولًا) مع مجموع كل يوم.
List<DayTotal> lastSevenDays(List<Entry> entries, DateTime now) {
  final DateTime today = Dates.dayOf(now);
  final List<DayTotal> days = <DayTotal>[];

  for (int offset = 6; offset >= 0; offset--) {
    // نحسب التاريخ بالطرح من اليوم بدل طرح مدة، حتى لا يغيّر التوقيت الصيفي اليوم.
    final DateTime day = DateTime(today.year, today.month, today.day - offset);
    double expense = 0;
    double income = 0;
    for (final Entry entry in entries) {
      if (!Dates.isSameDay(entry.date, day)) {
        continue;
      }
      if (entry.isExpense) {
        expense += entry.amount;
      } else {
        income += entry.amount;
      }
    }
    days.add(DayTotal(day: day, expense: expense, income: income));
  }

  return days;
}
