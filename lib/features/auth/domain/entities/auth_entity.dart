import 'package:equatable/equatable.dart';

class AuthEntity extends Equatable {
  final String uid;
  final String email;
  final String? displayName;
  final bool isEmailVerified;

  const AuthEntity({
    required this.uid,
    required this.email,
    this.displayName,
    this.isEmailVerified = false,
  });

  @override
  List<Object?> get props => [uid, email, displayName, isEmailVerified];
}