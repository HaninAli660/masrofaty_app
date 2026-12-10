import 'package:firebase_auth/firebase_auth.dart';
import 'package:get_it/get_it.dart';
import 'package:hive_flutter/hive_flutter.dart';

import 'package:masrofaty_app/features/auth/data/datasources/auth_remote_data_source.dart';
import 'package:masrofaty_app/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:masrofaty_app/features/auth/domain/repositories/auth_repository.dart';
import 'package:masrofaty_app/features/auth/domain/usecases/get_current_user_usecase.dart';
import 'package:masrofaty_app/features/auth/domain/usecases/register_usecase.dart';
import 'package:masrofaty_app/features/auth/domain/usecases/reset_password_usecase.dart';
import 'package:masrofaty_app/features/auth/domain/usecases/sign_in_usecase.dart';
import 'package:masrofaty_app/features/auth/domain/usecases/sign_out_usecase.dart';
import 'package:masrofaty_app/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:masrofaty_app/features/expenses/data/datasources/expense_local_data_source.dart';
import 'package:masrofaty_app/features/expenses/data/repositories/expense_repository_impl.dart';
import 'package:masrofaty_app/features/expenses/domain/repositories/expense_repository.dart';
import 'package:masrofaty_app/features/expenses/domain/usecases/expense_usecases.dart';
import 'package:masrofaty_app/features/expenses/presentation/cubit/expenses_cubit.dart';

final sl = GetIt.instance;

Future<void> initDependencies() async {
  // Hive (Hive.initFlutter() بتتنادى في main.dart)
  final expenseBox = await Hive.openBox(ExpenseLocalDataSourceImpl.boxName);
  sl.registerLazySingleton(() => expenseBox);

  // Expenses (Data)
  sl.registerLazySingleton<ExpenseLocalDataSource>(
        () => ExpenseLocalDataSourceImpl(sl()),
  );
  sl.registerLazySingleton<ExpenseRepository>(
        () => ExpenseRepositoryImpl(sl()),
  );

  // Expenses (Use cases)
  sl.registerLazySingleton(() => GetExpenses(sl()));
  sl.registerLazySingleton(() => AddExpense(sl()));
  sl.registerLazySingleton(() => UpdateExpense(sl()));
  sl.registerLazySingleton(() => DeleteExpense(sl()));

  // Auth (Data)
  sl.registerLazySingleton<FirebaseAuth>(() => FirebaseAuth.instance);
  sl.registerLazySingleton<AuthRemoteDataSource>(
        () => AuthRemoteDataSource(sl()),
  );
  sl.registerLazySingleton<AuthRepository>(
        () => AuthRepositoryImpl(sl()),
  );

  // Auth (Use cases)
  sl.registerLazySingleton(() => SignInUseCase(sl()));
  sl.registerLazySingleton(() => RegisterUseCase(sl()));
  sl.registerLazySingleton(() => ResetPasswordUseCase(sl()));
  sl.registerLazySingleton(() => SignOutUseCase(sl()));
  sl.registerLazySingleton(() => GetCurrentUserUseCase(sl()));

  // Cubits
  sl.registerFactory(
        () => ExpensesCubit(
      getExpenses: sl(),
      addExpense: sl(),
      updateExpense: sl(),
      deleteExpense: sl(),
    ),
  );
  sl.registerFactory(
        () => AuthCubit(
      signInUseCase: sl(),
      registerUseCase: sl(),
      resetPasswordUseCase: sl(),
      signOutUseCase: sl(),
      getCurrentUserUseCase: sl(),
    ),
  );
}