import 'dart:convert';

import 'package:flutter_expenses/data/entries_store.dart';
import 'package:flutter_expenses/data/entry_repository.dart';
import 'package:flutter_expenses/models/entry.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

Entry makeEntry({
  int? id,
  EntryType type = EntryType.expense,
  double amount = 10,
  String category = 'طعام',
  String? note,
  DateTime? date,
  DateTime? createdAt,
}) {
  final DateTime day = date ?? DateTime(2026, 12, 18);
  return Entry(
    id: id,
    type: type,
    amount: amount,
    category: category,
    note: note,
    date: day,
    createdAt: createdAt ?? DateTime(2026, 12, 18, 9),
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
  });

  test('starts with an empty list', () async {
    expect(await EntryRepository().loadAll(), isEmpty);
  });

  test('insert gives each entry an id and keeps it for a new instance',
      () async {
    final EntryRepository repository = EntryRepository();
    final Entry first = await repository.insert(makeEntry(amount: 10));
    final Entry second = await repository.insert(makeEntry(amount: 20));

    expect(first.id, 1);
    expect(second.id, 2);

    final List<Entry> reloaded = await EntryRepository().loadAll();
    expect(reloaded.length, 2);
    expect(reloaded.map((Entry entry) => entry.amount), <double>[20, 10]);
  });

  test('the entries are stored as one json list under a single key',
      () async {
    await EntryRepository().insert(
      makeEntry(amount: 12.5, note: 'غداء', date: DateTime(2026, 12, 17)),
    );

    final SharedPreferences preferences = await SharedPreferences.getInstance();
    final String? raw = preferences.getString(EntriesStore.storageKey);
    expect(raw, isNotNull);

    final List<dynamic> decoded = jsonDecode(raw!) as List<dynamic>;
    expect(decoded.length, 1);

    final Map<String, dynamic> item = decoded.single as Map<String, dynamic>;
    expect(item['id'], 1);
    expect(item['type'], 'expense');
    expect(item['amount'], 12.5);
    expect(item['category'], 'طعام');
    expect(item['note'], 'غداء');
    expect(item['date'], '2026-12-17');
    expect(item['created_at'], isA<int>());
  });

  test('an entry survives a round trip through json', () {
    final Entry original = makeEntry(
      id: 7,
      type: EntryType.income,
      amount: 250.75,
      category: 'راتب',
      note: 'شهر ديسمبر',
      date: DateTime(2026, 12, 1),
      createdAt: DateTime(2026, 12, 1, 8, 30),
    );

    final Entry restored = Entry.fromJson(original.toJson());

    expect(restored.id, original.id);
    expect(restored.type, original.type);
    expect(restored.amount, original.amount);
    expect(restored.category, original.category);
    expect(restored.note, original.note);
    expect(restored.date, original.date);
    expect(restored.createdAt, original.createdAt);
  });

  test('update replaces the matching entry only', () async {
    final EntryRepository repository = EntryRepository();
    final Entry first = await repository.insert(makeEntry(amount: 10));
    final Entry second = await repository.insert(makeEntry(amount: 20));

    await repository.update(second.copyWith(amount: 99, note: 'معدلة'));

    final List<Entry> reloaded = await repository.loadAll();
    expect(reloaded.length, 2);
    final Entry changed =
        reloaded.firstWhere((Entry entry) => entry.id == second.id);
    final Entry untouched =
        reloaded.firstWhere((Entry entry) => entry.id == first.id);
    expect(changed.amount, 99);
    expect(changed.note, 'معدلة');
    expect(untouched.amount, 10);
  });

  test('update without an id is refused', () async {
    expect(
      () => EntryRepository().update(makeEntry()),
      throwsArgumentError,
    );
  });

  test('delete removes only that entry', () async {
    final EntryRepository repository = EntryRepository();
    final Entry first = await repository.insert(makeEntry(amount: 10));
    await repository.insert(makeEntry(amount: 20));

    await repository.delete(first.id!);

    final List<Entry> reloaded = await repository.loadAll();
    expect(reloaded.length, 1);
    expect(reloaded.single.amount, 20);
  });

  test('loadAll orders newest day first, then newest creation', () async {
    final EntryRepository repository = EntryRepository();
    await repository.insert(
      makeEntry(amount: 1, date: DateTime(2026, 12, 17)),
    );
    await repository.insert(
      makeEntry(amount: 2, date: DateTime(2026, 12, 18)),
    );
    await repository.insert(
      makeEntry(
        amount: 3,
        date: DateTime(2026, 12, 18),
        createdAt: DateTime(2026, 12, 18, 20),
      ),
    );

    final List<Entry> entries = await repository.loadAll();
    expect(entries.map((Entry entry) => entry.amount), <double>[3, 2, 1]);
  });
}
