import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/entities/expense.dart';
import '../cubit/expenses_cubit.dart';

class AddExpensePage extends StatefulWidget {
  const AddExpensePage({super.key, this.expense});
  final Expense? expense;
  @override
  State<AddExpensePage> createState() => _AddExpensePageState();
}

class _AddExpensePageState extends State<AddExpensePage> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _title;
  late final TextEditingController _amount;
  late ExpenseType _type;
  late DateTime _date;
  late String _category;
  bool get _editing => widget.expense != null;

  static const _categories = ['Food', 'Transport', 'Shopping', 'Bills', 'Health', 'Home', 'Fun', 'Other'];
  @override
  void initState() {
    super.initState();
    final e = widget.expense;
    _title = TextEditingController(text: e?.title ?? '');
    _amount = TextEditingController(text: e == null ? '' : e.amount.toString());
    _type = e?.type ?? ExpenseType.expense;
    _date = e?.date ?? DateTime.now();
    _category = _categories.contains(e?.category) ? e!.category : _categories.first;
  }
  @override
  void dispose() { _title.dispose(); _amount.dispose(); super.dispose(); }

  Future<void> _pickDate() async {
    final value = await showDatePicker(context: context, initialDate: _date,
      firstDate: DateTime(2020), lastDate: DateTime(2100));
    if (value != null) setState(() => _date = value);
  }
  void _save() {
    if (!_formKey.currentState!.validate()) return;
    final value = double.parse(_amount.text.trim().replaceAll(',', '.'));
    final item = Expense(id: widget.expense?.id ?? DateTime.now().microsecondsSinceEpoch.toString(),
      title: _title.text.trim(), amount: value, category: _category, type: _type, date: _date);
    final cubit = context.read<ExpensesCubit>();
    if (_editing) { cubit.update(item); } else { cubit.add(item); }
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final ar = Localizations.localeOf(context).languageCode == 'ar';
    final names = ar ? ['طعام', 'مواصلات', 'تسوق', 'فواتير', 'صحة', 'منزل', 'ترفيه', 'أخرى'] : _categories;
    return Scaffold(appBar: AppBar(title: Text(_editing ? (ar ? 'تعديل الحركة' : 'Edit transaction') : (ar ? 'حركة جديدة' : 'New transaction'))),
      body: Form(key: _formKey, child: ListView(padding: const EdgeInsets.all(20), children: [
        Container(padding: const EdgeInsets.all(5), decoration: BoxDecoration(color: const Color(0xFFEAF0F0), borderRadius: BorderRadius.circular(16)),
          child: SegmentedButton<ExpenseType>(segments: [
            ButtonSegment(value: ExpenseType.expense, label: Text(ar ? 'مصروف' : 'Expense'), icon: const Icon(Icons.north_east_rounded)),
            ButtonSegment(value: ExpenseType.income, label: Text(ar ? 'دخل' : 'Income'), icon: const Icon(Icons.south_west_rounded)),
          ], selected: {_type}, onSelectionChanged: (v) => setState(() => _type = v.first))),
        const SizedBox(height: 22),
        Text(ar ? 'تفاصيل الحركة' : 'Transaction details', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800)),
        const SizedBox(height: 12),
        TextFormField(controller: _title, textInputAction: TextInputAction.next,
          decoration: InputDecoration(labelText: ar ? 'الوصف' : 'Description', hintText: ar ? 'مثال: مشتريات الأسبوع' : 'e.g. Weekly groceries', prefixIcon: const Icon(Icons.edit_note_rounded)),
          validator: (v) => v == null || v.trim().isEmpty ? (ar ? 'اكتب وصف الحركة' : 'Enter a description') : null),
        const SizedBox(height: 14),
        TextFormField(controller: _amount, keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: InputDecoration(labelText: ar ? 'المبلغ بالجنيه المصري' : 'Amount in EGP', prefixIcon: const Icon(Icons.payments_outlined)),
          validator: (v) { final n = double.tryParse((v ?? '').trim().replaceAll(',', '.')); return n == null || n <= 0 ? (ar ? 'اكتب مبلغاً صحيحاً' : 'Enter a valid amount') : null; }),
        const SizedBox(height: 14),
        DropdownButtonFormField<String>(value: names[_categories.indexOf(_category)],
          decoration: InputDecoration(labelText: ar ? 'التصنيف' : 'Category', prefixIcon: const Icon(Icons.category_outlined)),
          items: [for (final item in names) DropdownMenuItem(value: item, child: Text(item))],
          onChanged: (value) { if (value != null) setState(() => _category = _categories[names.indexOf(value)]); }),
        const SizedBox(height: 8), Card(margin: EdgeInsets.zero, child: ListTile(onTap: _pickDate,
          leading: const Icon(Icons.calendar_month_rounded), title: Text(ar ? 'التاريخ' : 'Date'),
          trailing: Text(_date.day.toString() + '/' + _date.month.toString() + '/' + _date.year.toString()))),
        const SizedBox(height: 24), SizedBox(height: 54, child: FilledButton.icon(onPressed: _save,
          icon: const Icon(Icons.check_rounded), label: Text(_editing ? (ar ? 'حفظ التعديلات' : 'Save changes') : (ar ? 'حفظ الحركة' : 'Save transaction')))),
      ])));
  }
}
