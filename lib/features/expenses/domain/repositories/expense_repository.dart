import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../entities/expense.dart';

abstract class ExpenseRepository {
  Future<Either<Failure, List<Expense>>> getExpenses();
  Future<Either<Failure, Unit>> addExpense(Expense expense);
  Future<Either<Failure, Unit>> updateExpense(Expense expense);
  Future<Either<Failure, Unit>> deleteExpense(String id);
}
