import 'package:dartz/dartz.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/error/failures.dart';
import '../../domain/entities/expense.dart';
import '../../domain/usecases/expense_usecases.dart';
import 'expenses_state.dart';

class ExpensesCubit extends Cubit<ExpensesState> {
  final GetExpenses _getExpenses;
  final AddExpense _addExpense;
  final UpdateExpense _updateExpense;
  final DeleteExpense _deleteExpense;

  ExpensesCubit({
    required GetExpenses getExpenses,
    required AddExpense addExpense,
    required UpdateExpense updateExpense,
    required DeleteExpense deleteExpense,
  })  : _getExpenses = getExpenses,
        _addExpense = addExpense,
        _updateExpense = updateExpense,
        _deleteExpense = deleteExpense,
        super(const ExpensesState());

  Future<void> load() async {
    if (state.expenses.isEmpty) {
      emit(state.copyWith(status: ExpensesStatus.loading));
    }
    final result = await _getExpenses();
    result.fold(
          (_) => emit(state.copyWith(
        status: ExpensesStatus.failure,
        message: 'تعذر تحميل البيانات',
      )),
          (list) => emit(state.copyWith(
        status: ExpensesStatus.success,
        expenses: list,
      )),
    );
  }

  Future<void> add(Expense e) => _run(() => _addExpense(e));
  Future<void> update(Expense e) => _run(() => _updateExpense(e));
  Future<void> delete(String id) => _run(() => _deleteExpense(id));

  Future<void> _run(Future<Either<Failure, Unit>> Function() action) async {
    final result = await action();
    await result.fold(
          (_) async => emit(state.copyWith(
        status: ExpensesStatus.failure,
        message: 'حصلت مشكلة أثناء الحفظ',
      )),
          (_) => load(),
    );
  }
}
