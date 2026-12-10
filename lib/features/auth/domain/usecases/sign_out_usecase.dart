import 'package:dartz/dartz.dart';
import 'package:masrofaty_app/core/error/failures.dart';
import 'package:masrofaty_app/features/auth/domain/repositories/auth_repository.dart';

class SignOutUseCase {
  final AuthRepository repository;
  SignOutUseCase(this.repository);
  Future<Either<Failure, void>> call() => repository.signOut();
}
