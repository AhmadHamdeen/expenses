import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../data/entry_repository.dart';
import '../models/category.dart';
import '../models/entry.dart';
import '../utils/dates.dart';
import '../utils/formatting.dart';

/// شاشة إضافة حركة جديدة أو تعديل حركة موجودة.
class EntryFormScreen extends StatefulWidget {
  const EntryFormScreen({super.key, this.entry});

  /// الحركة المطلوب تعديلها، أو `null` عند إضافة حركة جديدة.
  final Entry? entry;

  @override
  State<EntryFormScreen> createState() => _EntryFormScreenState();
}

class _EntryFormScreenState extends State<EntryFormScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final EntryRepository _repository = EntryRepository();
  final TextEditingController _amountController = TextEditingController();
  final TextEditingController _noteController = TextEditingController();

  late EntryType _type;
  late String _category;
  late DateTime _date;
  bool _saving = false;

  bool get _isEditing => widget.entry != null;

  @override
  void initState() {
    super.initState();
    final Entry? entry = widget.entry;
    _type = entry?.type ?? EntryType.expense;
    _category = entry?.category ?? Categories.forType(_type).first;
    _date = entry?.date ?? Dates.today();
    if (entry != null) {
      _amountController.text = Formats.plainInput(entry.amount);
      _noteController.text = entry.note ?? '';
    }
  }

  @override
  void dispose() {
    _amountController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  void _selectType(EntryType type) {
    if (type == _type) {
      return;
    }
    setState(() {
      _type = type;
      final List<String> names = Categories.forType(type);
      if (!names.contains(_category)) {
        _category = names.first;
      }
    });
  }

  Future<void> _pickDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2000),
      lastDate: DateTime(Dates.today().year + 1, 12, 31),
      locale: const Locale('ar'),
      helpText: 'اختر تاريخ الحركة',
    );
    if (picked == null || !mounted) {
      return;
    }
    setState(() {
      _date = Dates.dayOf(picked);
    });
  }

  Future<void> _save() async {
    final FormState? form = _formKey.currentState;
    if (form == null || !form.validate()) {
      return;
    }
    final double? amount = Formats.parseAmount(_amountController.text);
    if (amount == null) {
      return;
    }

    final String note = _noteController.text.trim();
    final Entry entry = Entry(
      id: widget.entry?.id,
      type: _type,
      amount: amount,
      category: _category,
      note: note.isEmpty ? null : note,
      date: _date,
      createdAt: widget.entry?.createdAt ?? DateTime.now(),
    );

    setState(() {
      _saving = true;
    });

    try {
      if (_isEditing) {
        await _repository.update(entry);
      } else {
        await _repository.insert(entry);
      }
    } catch (error) {
      if (!mounted) {
        return;
      }
      setState(() {
        _saving = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('تعذر حفظ الحركة: $error')),
      );
      return;
    }

    if (!mounted) {
      return;
    }
    Navigator.of(context).pop(true);
  }

  Future<void> _delete() async {
    final int? id = widget.entry?.id;
    if (id == null) {
      return;
    }
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: const Text('حذف الحركة'),
          content: const Text('سيتم حذف هذه الحركة نهائيًا. هل تريد المتابعة؟'),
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
    try {
      await _repository.delete(id);
    } catch (error) {
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('تعذر حذف الحركة: $error')),
      );
      return;
    }
    if (!mounted) {
      return;
    }
    Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final List<String> categories = Categories.forType(_type);

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'تعديل حركة' : 'حركة جديدة'),
      ),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
            children: <Widget>[
              SegmentedButton<EntryType>(
                segments: const <ButtonSegment<EntryType>>[
                  ButtonSegment<EntryType>(
                    value: EntryType.expense,
                    label: Text('مصروف'),
                    icon: Icon(Icons.arrow_upward),
                  ),
                  ButtonSegment<EntryType>(
                    value: EntryType.income,
                    label: Text('دخل'),
                    icon: Icon(Icons.arrow_downward),
                  ),
                ],
                selected: <EntryType>{_type},
                onSelectionChanged: (Set<EntryType> selection) {
                  if (selection.isNotEmpty) {
                    _selectType(selection.first);
                  }
                },
                showSelectedIcon: false,
              ),
              const SizedBox(height: 20),
              TextFormField(
                controller: _amountController,
                autofocus: !_isEditing,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                textInputAction: TextInputAction.next,
                inputFormatters: <TextInputFormatter>[
                  FilteringTextInputFormatter.allow(
                    RegExp('[0-9\u0660-\u0669.,\u066B\u066C]'),
                  ),
                ],
                decoration: const InputDecoration(
                  labelText: 'المبلغ',
                  suffixText: Formats.currency,
                  prefixIcon: Icon(Icons.payments_outlined),
                  border: OutlineInputBorder(),
                ),
                validator: (String? value) {
                  if (value == null || Formats.parseAmount(value) == null) {
                    return 'اكتب مبلغًا صحيحًا أكبر من صفر';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 20),
              Text('الفئة', style: theme.textTheme.titleSmall),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: <Widget>[
                  for (final String name in categories)
                    ChoiceChip(
                      label: Text(name),
                      selected: _category == name,
                      onSelected: (bool selected) {
                        if (selected) {
                          setState(() {
                            _category = name;
                          });
                        }
                      },
                    ),
                ],
              ),
              const SizedBox(height: 20),
              Text('التاريخ', style: theme.textTheme.titleSmall),
              const SizedBox(height: 8),
              Row(
                children: <Widget>[
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: _pickDate,
                      icon: const Icon(Icons.event),
                      label: Text(Dates.shortDate(_date)),
                    ),
                  ),
                  const SizedBox(width: 8),
                  TextButton(
                    onPressed: () {
                      setState(() {
                        _date = Dates.today();
                      });
                    },
                    child: const Text('اليوم'),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              TextFormField(
                controller: _noteController,
                textInputAction: TextInputAction.done,
                minLines: 1,
                maxLines: 2,
                decoration: const InputDecoration(
                  labelText: 'ملاحظة (اختياري)',
                  prefixIcon: Icon(Icons.notes),
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 28),
              FilledButton.icon(
                onPressed: _saving ? null : _save,
                icon: _saving
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.check),
                label: Text(_isEditing ? 'حفظ التعديلات' : 'حفظ'),
              ),
              if (_isEditing) ...<Widget>[
                const SizedBox(height: 8),
                TextButton.icon(
                  onPressed: _saving ? null : _delete,
                  icon: const Icon(Icons.delete_outline),
                  label: const Text('حذف الحركة'),
                  style: TextButton.styleFrom(
                    foregroundColor: theme.colorScheme.error,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
