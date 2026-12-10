import '../../domain/entities/expense.dart';

class ExpenseModel extends Expense {
  const ExpenseModel({
    required super.id,
    required super.title,
    required super.amount,
    required super.category,
    required super.type,
    required super.date,
  });

  factory ExpenseModel.fromEntity(Expense e) => ExpenseModel(
    id: e.id,
    title: e.title,
    amount: e.amount,
    category: e.category,
    type: e.type,
    date: e.date,
  );

  factory ExpenseModel.fromMap(Map<dynamic, dynamic> map) => ExpenseModel(
    id: map['id'] as String,
    title: map['title'] as String,
    amount: (map['amount'] as num).toDouble(),
    category: map['category'] as String,
    type: ExpenseType.values[map['type'] as int],
    date: DateTime.parse(map['date'] as String),
  );

  Map<String, dynamic> toMap() => {
    'id': id,
    'title': title,
    'amount': amount,
    'category': category,
    'type': type.index,
    'date': date.toIso8601String(),
  };
}
