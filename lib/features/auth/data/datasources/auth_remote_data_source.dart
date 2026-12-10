import 'package:firebase_auth/firebase_auth.dart';
import 'package:masrofaty_app/features/auth/domain/entities/auth_entity.dart';

class AuthRemoteDataSource {
  final FirebaseAuth _firebaseAuth;
  AuthRemoteDataSource(this._firebaseAuth);

  Future<AuthEntity> signInWithEmailAndPassword({
    required String email,
    required String password,
  }) async {
    final credential = await _firebaseAuth.signInWithEmailAndPassword(
      email: email,
      password: password,
    );
    return _toAuthEntity(credential.user!);
  }

  Future<AuthEntity> registerWithEmailAndPassword({
    required String email,
    required String password,
  }) async {
    final credential = await _firebaseAuth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );
    await credential.user!.sendEmailVerification();
    return _toAuthEntity(credential.user!);
  }

  Future<void> sendPasswordResetEmail({
    required String email,
  }) async {
    await _firebaseAuth.sendPasswordResetEmail(email: email);
  }

  Future<void> signOut() async {
    await _firebaseAuth.signOut();
  }

  AuthEntity? getCurrentUser() {
    final user = _firebaseAuth.currentUser;
    return user != null ? _toAuthEntity(user) : null;
  }

  Stream<AuthEntity?> get authStateChanges {
    return _firebaseAuth.authStateChanges().map((user) {
      return user != null ? _toAuthEntity(user) : null;
    });
  }

  AuthEntity _toAuthEntity(User user) {
    return AuthEntity(
      uid: user.uid,
      email: user.email ?? '',
      displayName: user.displayName,
      isEmailVerified: user.emailVerified,
    );
  }
}