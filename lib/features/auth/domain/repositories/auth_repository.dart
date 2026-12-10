import 'package:dartz/dartz.dart';
import 'package:masrofaty_app/core/error/failures.dart';
import '../entities/auth_entity.dart';

abstract class AuthRepository {
  Future<Either<Failure, AuthEntity>> signInWithEmailAndPassword({required String email, required String password});
  Future<Either<Failure, AuthEntity>> registerWithEmailAndPassword({required String email, required String password});
  Future<Either<Failure, void>> sendPasswordResetEmail({required String email});
  Future<Either<Failure, void>> signOut();
  Future<Either<Failure, AuthEntity?>> getCurrentUser();
  Stream<AuthEntity?> get authStateChanges;
}
