import '../utils/dates.dart';

/// نوع الحركة: مصروف أو دخل.
enum EntryType {
  expense('expense', 'مصروف'),
  income('income', 'دخل');

  const EntryType(this.storageValue, this.label);

  /// القيمة المخزنة في ملف JSON.
  final String storageValue;

  /// الاسم المعروض في الواجهة.
  final String label;

  /// يقرأ النوع من القيمة المخزنة، والمجهول يُعامل كمصروف.
  static EntryType fromStorageValue(String? value) =>
      value == EntryType.income.storageValue
          ? EntryType.income
          : EntryType.expense;
}

/// حركة مالية واحدة: مصروف أو دخل.
class Entry {
  const Entry({
    this.id,
    required this.type,
    required this.amount,
    required this.category,
    this.note,
    required this.date,
    required this.createdAt,
  });

  /// ينشئ حركة من عنصر داخل القائمة المحفوظة.
  factory Entry.fromJson(Map<String, Object?> json) {
    return Entry(
      id: (json['id'] as num?)?.toInt(),
      type: EntryType.fromStorageValue(json['type'] as String?),
      amount: (json['amount'] as num).toDouble(),
      category: json['category'] as String? ?? '',
      note: json['note'] as String?,
      date: Dates.parseDayKey(json['date'] as String),
      createdAt: DateTime.fromMillisecondsSinceEpoch(
        (json['created_at'] as num).toInt(),
      ),
    );
  }

  /// المعرّف، و`null` قبل أول حفظ.
  final int? id;

  final EntryType type;

  /// المبلغ بالجنيه المصري، ويكون موجبًا دائمًا.
  final double amount;

  /// اسم الفئة، مثل: طعام.
  final String category;

  /// ملاحظة اختيارية.
  final String? note;

  /// تاريخ الحركة بدون وقت.
  final DateTime date;

  /// وقت الإنشاء، لترتيب حركات اليوم نفسه.
  final DateTime createdAt;

  bool get isExpense => type == EntryType.expense;

  Entry copyWith({
    int? id,
    EntryType? type,
    double? amount,
    String? category,
    String? note,
    DateTime? date,
    DateTime? createdAt,
  }) {
    return Entry(
      id: id ?? this.id,
      type: type ?? this.type,
      amount: amount ?? this.amount,
      category: category ?? this.category,
      note: note ?? this.note,
      date: date ?? this.date,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  /// بيانات الحركة كما تُحفظ في ملف JSON.
  ///
  /// أسماء الحقول هي نفسها أسماء الأعمدة القديمة، فالشكل واحد والفرق فقط أن
  /// التخزين صار قائمة JSON بدل جدول SQLite.
  Map<String, Object?> toJson() {
    return <String, Object?>{
      'id': id,
      'type': type.storageValue,
      'amount': amount,
      'category': category,
      'note': note,
      'date': Dates.dayKey(date),
      'created_at': createdAt.millisecondsSinceEpoch,
    };
  }
}
