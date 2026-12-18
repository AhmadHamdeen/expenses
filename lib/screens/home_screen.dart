import 'package:material_ui/material_ui.dart';

import '../data/entry_repository.dart';
import '../models/entry.dart';
import '../models/stats.dart';
import '../utils/dates.dart';
import '../utils/formatting.dart';
import '../widgets/day_header.dart';
import '../widgets/empty_entries.dart';
import '../widgets/entry_tile.dart';
import '../widgets/seven_day_chart.dart';
import '../widgets/summary_cards.dart';
import 'entry_form_screen.dart';

/// الشاشة الرئيسية: الإجماليات، رسم آخر سبعة أيام، وقائمة الحركات باليوم.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final EntryRepository _repository = EntryRepository();

  List<Entry> _entries = <Entry>[];
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final List<Entry> entries = await _repository.loadAll();
      if (!mounted) {
        return;
      }
      setState(() {
        _entries = entries;
        _loading = false;
        _error = null;
      });
    } catch (error) {
      if (!mounted) {
        return;
      }
      setState(() {
        _loading = false;
        _error = 'تعذر قراءة البيانات: $error';
      });
    }
  }

  void _retry() {
    setState(() {
      _loading = true;
      _error = null;
    });
    _load();
  }

  Future<void> _openForm({Entry? entry}) async {
    final bool? saved = await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(
        builder: (BuildContext routeContext) => EntryFormScreen(entry: entry),
      ),
    );
    if (saved == true) {
      await _load();
    }
  }

  Future<void> _confirmDelete(Entry entry) async {
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: const Text('حذف الحركة'),
          content: Text(
            'سيتم حذف "${entry.category}" بمبلغ '
            '${Formats.money(entry.amount)} نهائيًا.',
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('إلغاء'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: const Text('حذف'),
            ),
          ],
        );
      },
    );

    if (confirmed != true) {
      return;
    }
    final int? id = entry.id;
    if (id == null) {
      return;
    }
    try {
      await _repository.delete(id);
    } catch (error) {
      if (!mounted) {
        return;
      }
      _showMessage('تعذر حذف الحركة: $error');
      return;
    }
    if (!mounted) {
      return;
    }
    await _load();
    if (!mounted) {
      return;
    }
    _showMessage('تم حذف الحركة');
  }

  void _showMessage(String text) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(text)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('مصروفاتي'),
        actions: <Widget>[
          IconButton(
            onPressed: _loading ? null : _load,
            icon: const Icon(Icons.refresh),
            tooltip: 'تحديث',
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openForm(),
        icon: const Icon(Icons.add),
        label: const Text('إضافة'),
      ),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_loading) {
      return const Center(child: CircularProgressIndicator());
    }

    final String? error = _error;
    if (error != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              const Icon(Icons.error_outline, size: 40),
              const SizedBox(height: 12),
              Text(
                error,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: _retry,
                child: const Text('إعادة المحاولة'),
              ),
            ],
          ),
        ),
      );
    }

    return _buildList();
  }

  Widget _buildList() {
    final DateTime now = DateTime.now();
    final Totals totals = Totals.fromEntries(_entries, now);
    final List<DayTotal> week = lastSevenDays(_entries, now);

    final Map<String, double> dayExpenses = <String, double>{};
    for (final Entry entry in _entries) {
      if (!entry.isExpense) {
        continue;
      }
      final String key = Dates.dayKey(entry.date);
      dayExpenses[key] = (dayExpenses[key] ?? 0) + entry.amount;
    }

    final List<Widget> children = <Widget>[
      SummaryCards(totals: totals),
      const SizedBox(height: 12),
      SevenDayChart(days: week),
      const SizedBox(height: 8),
    ];

    if (_entries.isEmpty) {
      children.add(const EmptyEntries());
    } else {
      String currentKey = '';
      for (final Entry entry in _entries) {
        final String key = Dates.dayKey(entry.date);
        if (key != currentKey) {
          currentKey = key;
          children.add(
            DayHeader(day: entry.date, expense: dayExpenses[key] ?? 0),
          );
        }
        children.add(
          EntryTile(
            entry: entry,
            onTap: () => _openForm(entry: entry),
            onDelete: () => _confirmDelete(entry),
          ),
        );
      }
    }

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
      children: children,
    );
  }
}
