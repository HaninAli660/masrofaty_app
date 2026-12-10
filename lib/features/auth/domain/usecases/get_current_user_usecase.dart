import 'package:dartz/dartz.dart';
import 'package:masrofaty_app/core/error/failures.dart';
import 'package:masrofaty_app/features/auth/domain/entities/auth_entity.dart';
import 'package:masrofaty_app/features/auth/domain/repositories/auth_repository.dart';

class GetCurrentUserUseCase {
  final AuthRepository repository;

  GetCurrentUserUseCase(this.repository);

  Future<Either<Failure, AuthEntity?>> call() {
    return repository.getCurrentUser();
  }
}
