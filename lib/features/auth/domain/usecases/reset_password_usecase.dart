import 'package:dartz/dartz.dart';
import 'package:masrofaty_app/core/error/failures.dart';
import 'package:masrofaty_app/features/auth/domain/repositories/auth_repository.dart';

class ResetPasswordUseCase {
  final AuthRepository repository;

  ResetPasswordUseCase(this.repository);

  Future<Either<Failure, void>> call({
    required String email,
  }) {
    return repository.sendPasswordResetEmail(email: email);
  }
}
