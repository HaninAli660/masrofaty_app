import 'package:dartz/dartz.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:masrofaty_app/core/error/failures.dart';
import 'package:masrofaty_app/features/auth/domain/entities/auth_entity.dart';
import 'package:masrofaty_app/features/auth/domain/repositories/auth_repository.dart';

import '../datasources/auth_remote_data_source.dart';

class AuthRepositoryImpl implements AuthRepository {
  final AuthRemoteDataSource remote;
  AuthRepositoryImpl(this.remote);

  @override
  Future<Either<Failure, AuthEntity>> signInWithEmailAndPassword({
    required String email,
    required String password,
  }) =>
      _guard(() => remote.signInWithEmailAndPassword(
        email: email,
        password: password,
      ));

  @override
  Future<Either<Failure, AuthEntity>> registerWithEmailAndPassword({
    required String email,
    required String password,
  }) =>
      _guard(() => remote.registerWithEmailAndPassword(
        email: email,
        password: password,
      ));

  @override
  Future<Either<Failure, void>> sendPasswordResetEmail({
    required String email,
  }) =>
      _guard<void>(() => remote.sendPasswordResetEmail(email: email));

  @override
  Future<Either<Failure, void>> signOut() =>
      _guard<void>(() => remote.signOut());

  @override
  Future<Either<Failure, AuthEntity?>> getCurrentUser() async {
    try {
      return Right(remote.getCurrentUser());
    } catch (_) {
      return const Left(ServerFailure('Something went wrong. Please try again.'));
    }
  }

  @override
  Stream<AuthEntity?> get authStateChanges => remote.authStateChanges;

  Future<Either<Failure, T>> _guard<T>(Future<T> Function() action) async {
    try {
      return Right(await action());
    } on FirebaseAuthException catch (e) {
      return Left(AuthFailure(_messageFor(e.code)));
    } catch (_) {
      return const Left(ServerFailure('Something went wrong. Please try again.'));
    }
  }

  String _messageFor(String code) {
    switch (code) {
      case 'invalid-email':
        return 'The email address is not valid.';
      case 'user-not-found':
      case 'wrong-password':
      case 'invalid-credential':
        return 'Incorrect email or password.';
      case 'email-already-in-use':
        return 'This email is already registered.';
      case 'weak-password':
        return 'Password is too weak (at least 6 characters).';
      case 'network-request-failed':
        return 'No internet connection.';
      case 'too-many-requests':
        return 'Too many attempts. Please try again later.';
      default:
        return 'Something went wrong. Please try again.';
    }
  }
}