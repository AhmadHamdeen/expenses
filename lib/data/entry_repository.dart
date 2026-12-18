import '../models/entry.dart';
import 'entries_store.dart';

/// كل عمليات القراءة والكتابة على الحركات.
///
/// التطبيق شخصي وحجم البيانات صغير، لذلك نقرأ كل الحركات مرة واحدة ونحسب
/// الإجماليات في الذاكرة، ونحفظ القائمة كاملة بعد أي تعديل.
class EntryRepository {
  EntryRepository({EntriesStore? store}) : _store = store ?? EntriesStore();

  final EntriesStore _store;

  /// كل الحركات، الأحدث أولًا.
  Future<List<Entry>> loadAll() async {
    final List<Entry> entries = await _store.readAll();
    entries.sort(_newestFirst);
    return entries;
  }

  /// يضيف حركة جديدة ويعيدها بمعرّفها.
  Future<Entry> insert(Entry entry) async {
    final List<Entry> entries = await _store.readAll();
    final Entry saved = entry.copyWith(id: _nextId(entries));
    entries.add(saved);
    await _store.writeAll(entries);
    return saved;
  }

  /// يحدّث حركة موجودة.
  Future<void> update(Entry entry) async {
    final int? id = entry.id;
    if (id == null) {
      throw ArgumentError('لا يمكن تحديث حركة بدون معرّف');
    }
    final List<Entry> entries = await _store.readAll();
    final int index = entries.indexWhere((Entry item) => item.id == id);
    if (index == -1) {
      throw ArgumentError('لا توجد حركة بالمعرّف $id');
    }
    entries[index] = entry;
    await _store.writeAll(entries);
  }

  /// يحذف حركة بمعرّفها.
  Future<void> delete(int id) async {
    final List<Entry> entries = await _store.readAll();
    entries.removeWhere((Entry item) => item.id == id);
    await _store.writeAll(entries);
  }

  /// أول معرّف حر بعد أكبر معرّف محفوظ.
  int _nextId(List<Entry> entries) {
    int highest = 0;
    for (final Entry entry in entries) {
      final int? id = entry.id;
      if (id != null && id > highest) {
        highest = id;
      }
    }
    return highest + 1;
  }

  /// ترتيب القائمة: الأحدث يومًا، ثم الأحدث إنشاءً، ثم الأكبر معرّفًا.
  static int _newestFirst(Entry a, Entry b) {
    final int byDay = b.date.compareTo(a.date);
    if (byDay != 0) {
      return byDay;
    }
    final int byCreatedAt = b.createdAt.compareTo(a.createdAt);
    if (byCreatedAt != 0) {
      return byCreatedAt;
    }
    return (b.id ?? 0).compareTo(a.id ?? 0);
  }
}
