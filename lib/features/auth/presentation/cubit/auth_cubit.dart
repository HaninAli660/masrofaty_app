import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:masrofaty_app/features/auth/domain/entities/auth_entity.dart';
import 'package:masrofaty_app/features/auth/domain/usecases/get_current_user_usecase.dart';
import 'package:masrofaty_app/features/auth/domain/usecases/register_usecase.dart';
import 'package:masrofaty_app/features/auth/domain/usecases/reset_password_usecase.dart';
import 'package:masrofaty_app/features/auth/domain/usecases/sign_in_usecase.dart';
import 'package:masrofaty_app/features/auth/domain/usecases/sign_out_usecase.dart';

class AuthState extends Equatable {
  final bool loading;
  final AuthEntity? user;
  final String? error;

  const AuthState({this.loading = false, this.user, this.error});

  AuthState copyWith({
    bool? loading,
    AuthEntity? user,
    String? error,
    bool clearUser = false,
  }) =>
      AuthState(
        loading: loading ?? this.loading,
        user: clearUser ? null : user ?? this.user,
        error: error,
      );

  @override
  List<Object?> get props => [loading, user, error];
}

class AuthCubit extends Cubit<AuthState> {
  final SignInUseCase signInUseCase;
  final RegisterUseCase registerUseCase;
  final ResetPasswordUseCase resetPasswordUseCase;
  final SignOutUseCase signOutUseCase;
  final GetCurrentUserUseCase getCurrentUserUseCase;

  AuthCubit({
    required this.signInUseCase,
    required this.registerUseCase,
    required this.resetPasswordUseCase,
    required this.signOutUseCase,
    required this.getCurrentUserUseCase,
  }) : super(const AuthState());

  Future<void> signIn({
    required String email,
    required String password,
  }) async {
    emit(state.copyWith(loading: true, error: null));
    final result = await signInUseCase(email: email, password: password);
    result.fold(
          (failure) => emit(state.copyWith(loading: false, error: failure.message)),
          (user) => emit(state.copyWith(loading: false, user: user, error: null)),
    );
  }

  Future<void> register({
    required String email,
    required String password,
  }) async {
    emit(state.copyWith(loading: true, error: null));
    final result = await registerUseCase(email: email, password: password);
    result.fold(
          (failure) => emit(state.copyWith(loading: false, error: failure.message)),
          (user) => emit(state.copyWith(loading: false, user: user, error: null)),
    );
  }

  Future<bool> resetPassword({required String email}) async {
    emit(state.copyWith(loading: true, error: null));
    final result = await resetPasswordUseCase(email: email);
    return result.fold(
          (failure) {
        emit(state.copyWith(loading: false, error: failure.message));
        return false;
      },
          (_) {
        emit(state.copyWith(loading: false, error: null));
        return true;
      },
    );
  }

  Future<void> signOut() async {
    emit(state.copyWith(loading: true, error: null));
    final result = await signOutUseCase();
    result.fold(
          (failure) => emit(state.copyWith(loading: false, error: failure.message)),
          (_) => emit(state.copyWith(loading: false, clearUser: true, error: null)),
    );
  }

  Future<void> loadCurrentUser() async {
    emit(state.copyWith(loading: true, error: null));
    final result = await getCurrentUserUseCase();
    result.fold(
          (failure) => emit(state.copyWith(loading: false, error: failure.message)),
          (user) => emit(
        state.copyWith(
          loading: false,
          user: user,
          clearUser: user == null,
          error: null,
        ),
      ),
    );
  }
}