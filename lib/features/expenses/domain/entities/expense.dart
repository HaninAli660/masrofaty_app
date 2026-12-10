import 'package:equatable/equatable.dart';

enum ExpenseType { expense, income }

class Expense extends Equatable {
  final String id;
  final String title;
  final double amount;
  final String category;
  final ExpenseType type;
  final DateTime date;

  const Expense({
    required this.id,
    required this.title,
    required this.amount,
    required this.category,
    required this.type,
    required this.date,
  });

  @override
  List<Object?> get props => [id, title, amount, category, type, date];
}
