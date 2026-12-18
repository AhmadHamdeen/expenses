import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/entry.dart';

/// يخزّن كل الحركات في `shared_preferences` كقائمة JSON واحدة.
///
/// هذا التخزين يعمل بالكود نفسه على أندرويد وiOS والويب، بدون أي إعداد
/// إضافي وبدون ملفات عامل (worker) في الويب.
class EntriesStore {
  EntriesStore({Future<SharedPreferences> Function()? preferences})
      : _preferences = preferences ?? SharedPreferences.getInstance;

  /// مفتاح القائمة داخل التخزين.
  ///
  /// فيه رقم إصدار حتى يمكن تغيير شكل البيانات لاحقًا دون أن نقرأ بيانات
  /// قديمة بشكل خاطئ.
  static const String storageKey = 'entries_v1';

  final Future<SharedPreferences> Function() _preferences;

  /// كل الحركات كما حُفظت، أو قائمة فارغة عند أول تشغيل.
  Future<List<Entry>> readAll() async {
    final SharedPreferences preferences = await _preferences();
    final String? raw = preferences.getString(storageKey);
    if (raw == null || raw.trim().isEmpty) {
      return <Entry>[];
    }

    final Object? decoded = jsonDecode(raw);
    if (decoded is! List) {
      throw const FormatException('المحتوى المحفوظ ليس قائمة حركات');
    }

    final List<Entry> entries = <Entry>[];
    for (final Object? item in decoded) {
      if (item is Map) {
        entries.add(Entry.fromJson(item.cast<String, Object?>()));
      }
    }
    return entries;
  }

  /// يستبدل القائمة المحفوظة بالكامل بـ [entries].
  Future<void> writeAll(List<Entry> entries) async {
    final SharedPreferences preferences = await _preferences();
    final String raw = jsonEncode(
      <Map<String, Object?>>[
        for (final Entry entry in entries) entry.toJson(),
      ],
    );
    final bool saved = await preferences.setString(storageKey, raw);
    if (!saved) {
      throw StateError('تعذر حفظ البيانات على الجهاز');
    }
  }
}
