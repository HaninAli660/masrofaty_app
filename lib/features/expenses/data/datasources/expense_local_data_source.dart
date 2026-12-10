import 'package:hive/hive.dart';

import '../models/expense_model.dart';

abstract class ExpenseLocalDataSource {
  Future<List<ExpenseModel>> getExpenses();
  Future<void> saveExpense(ExpenseModel expense);
  Future<void> deleteExpense(String id);
}

class ExpenseLocalDataSourceImpl implements ExpenseLocalDataSource {
  static const String boxName = 'expenses_box';

  final Box box;
  ExpenseLocalDataSourceImpl(this.box);

  @override
  Future<List<ExpenseModel>> getExpenses() async {
    final list = box.values
        .map((e) => ExpenseModel.fromMap(Map<dynamic, dynamic>.from(e)))
        .toList();
    list.sort((a, b) => b.date.compareTo(a.date));
    return list;
  }

  @override
  Future<void> saveExpense(ExpenseModel expense) async {
    await box.put(expense.id, expense.toMap());
  }

  @override
  Future<void> deleteExpense(String id) async {
    await box.delete(id);
  }
}
