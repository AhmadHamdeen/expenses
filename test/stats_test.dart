import 'package:flutter_expenses/models/entry.dart';
import 'package:flutter_expenses/models/stats.dart';
import 'package:flutter_test/flutter_test.dart';

Entry makeEntry({
  required EntryType type,
  required double amount,
  required DateTime date,
}) {
  return Entry(
    id: 1,
    type: type,
    amount: amount,
    category: 'طعام',
    date: date,
    createdAt: date,
  );
}

void main() {
  final DateTime now = DateTime(2026, 12, 18);

  test('totals cover today, this month and the balance', () {
    final List<Entry> entries = <Entry>[
      makeEntry(type: EntryType.expense, amount: 50, date: DateTime(2026, 12, 18)),
      makeEntry(type: EntryType.expense, amount: 30, date: DateTime(2026, 12, 1)),
      makeEntry(type: EntryType.income, amount: 500, date: DateTime(2026, 12, 5)),
      makeEntry(type: EntryType.expense, amount: 99, date: DateTime(2026, 11, 30)),
      makeEntry(type: EntryType.income, amount: 77, date: DateTime(2026, 12, 31)),
    ];

    final Totals totals = Totals.fromEntries(entries, now);

    expect(totals.todayExpense, 50);
    expect(totals.monthExpense, 80);
    expect(totals.monthIncome, 577);
    expect(totals.balance, 497);
  });

  test('the last seven days are oldest first and end today', () {
    final List<DayTotal> days = lastSevenDays(<Entry>[], now);

    expect(days.length, 7);
    expect(days.first.day, DateTime(2026, 12, 12));
    expect(days.last.day, DateTime(2026, 12, 18));
    expect(days.last.expense, 0);
  });

  test('each day bucket adds up its own entries', () {
    final List<Entry> entries = <Entry>[
      makeEntry(type: EntryType.expense, amount: 10, date: DateTime(2026, 12, 18)),
      makeEntry(type: EntryType.expense, amount: 5, date: DateTime(2026, 12, 18)),
      makeEntry(type: EntryType.income, amount: 100, date: DateTime(2026, 12, 17)),
    ];

    final List<DayTotal> days = lastSevenDays(entries, now);

    expect(days.last.expense, 15);
    expect(days.last.income, 0);
    expect(days[5].income, 100);
    expect(days[5].expense, 0);
  });
}
