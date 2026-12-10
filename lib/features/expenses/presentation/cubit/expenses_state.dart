import 'package:equatable/equatable.dart';

import '../../domain/entities/expense.dart';

enum ExpensesStatus { initial, loading, success, failure }

class ExpensesState extends Equatable {
  final ExpensesStatus status;
  final List<Expense> expenses;
  final String? message;

  const ExpensesState({
    this.status = ExpensesStatus.initial,
    this.expenses = const [],
    this.message,
  });

  double get totalIncome => expenses
      .where((e) => e.type == ExpenseType.income)
      .fold(0.0, (sum, e) => sum + e.amount);

  double get totalExpense => expenses
      .where((e) => e.type == ExpenseType.expense)
      .fold(0.0, (sum, e) => sum + e.amount);

  double get balance => totalIncome - totalExpense;

  ExpensesState copyWith({
    ExpensesStatus? status,
    List<Expense>? expenses,
    String? message,
  }) =>
      ExpensesState(
        status: status ?? this.status,
        expenses: expenses ?? this.expenses,
        message: message,
      );

  @override
  List<Object?> get props => [status, expenses, message];
}
