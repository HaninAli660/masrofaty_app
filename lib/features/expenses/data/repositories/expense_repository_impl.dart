import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../../domain/entities/expense.dart';
import '../../domain/repositories/expense_repository.dart';
import '../datasources/expense_local_data_source.dart';
import '../models/expense_model.dart';

class ExpenseRepositoryImpl implements ExpenseRepository {
  final ExpenseLocalDataSource localDataSource;
  ExpenseRepositoryImpl(this.localDataSource);

  @override
  Future<Either<Failure, List<Expense>>> getExpenses() async {
    try {
      final result = await localDataSource.getExpenses();
      return Right(result);
    } catch (_) {
      return const Left(CacheFailure('Expense local storage operation failed.'));
    }
  }

  @override
  Future<Either<Failure, Unit>> addExpense(Expense expense) async {
    try {
      await localDataSource.saveExpense(ExpenseModel.fromEntity(expense));
      return const Right(unit);
    } catch (_) {
      return const Left(CacheFailure('Expense local storage operation failed.'));
    }
  }

  @override
  Future<Either<Failure, Unit>> updateExpense(Expense expense) async {
    try {
      await localDataSource.saveExpense(ExpenseModel.fromEntity(expense));
      return const Right(unit);
    } catch (_) {
      return const Left(CacheFailure('Expense local storage operation failed.'));
    }
  }

  @override
  Future<Either<Failure, Unit>> deleteExpense(String id) async {
    try {
      await localDataSource.deleteExpense(id);
      return const Right(unit);
    } catch (_) {
      return const Left(CacheFailure('Expense local storage operation failed.'));
    }
  }
}
