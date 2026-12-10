import 'package:dartz/dartz.dart';
import 'package:masrofaty_app/core/error/failures.dart';
import 'package:masrofaty_app/features/auth/domain/entities/auth_entity.dart';
import 'package:masrofaty_app/features/auth/domain/repositories/auth_repository.dart';

class RegisterUseCase {
  final AuthRepository repository;

  RegisterUseCase(this.repository);

  Future<Either<Failure, AuthEntity>> call({
    required String email,
    required String password,
  }) {
    return repository.registerWithEmailAndPassword(
      email: email,
      password: password,
    );
  }
}
