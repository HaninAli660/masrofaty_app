import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../entities/expense.dart';
import '../repositories/expense_repository.dart';

class GetExpenses {
  final ExpenseRepository repository;
  GetExpenses(this.repository);

  Future<Either<Failure, List<Expense>>> call() => repository.getExpenses();
}

class AddExpense {
  final ExpenseRepository repository;
  AddExpense(this.repository);

  Future<Either<Failure, Unit>> call(Expense expense) =>
      repository.addExpense(expense);
}

class UpdateExpense {
  final ExpenseRepository repository;
  UpdateExpense(this.repository);

  Future<Either<Failure, Unit>> call(Expense expense) =>
      repository.updateExpense(expense);
}

class DeleteExpense {
  final ExpenseRepository repository;
  DeleteExpense(this.repository);

  Future<Either<Failure, Unit>> call(String id) =>
      repository.deleteExpense(id);
}
