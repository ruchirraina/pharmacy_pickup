import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:pharmacy_pickup/domain/models/auth_session.dart';
import 'package:pharmacy_pickup/domain/repositories/auth_repository.dart';
import 'package:pharmacy_pickup/presentation/core/providers.dart';

/// Immutable UI state for customer authentication.
class AuthState {
  const AuthState({
    this.isInitializing = true,
    this.isSubmitting = false,
    this.session,
    this.errorMessage,
  });

  final bool isInitializing;
  final bool isSubmitting;
  final AuthSession? session;
  final String? errorMessage;

  bool get isAuthenticated => session != null;

  AuthState copyWith({
    bool? isInitializing,
    bool? isSubmitting,
    AuthSession? session,
    bool clearSession = false,
    String? errorMessage,
    bool clearError = false,
  }) {
    return AuthState(
      isInitializing: isInitializing ?? this.isInitializing,
      isSubmitting: isSubmitting ?? this.isSubmitting,
      session: clearSession ? null : (session ?? this.session),
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }
}

/// ViewModel handling mock sign-in, session restoration, and sign-out.
class AuthViewModel extends StateNotifier<AuthState> {
  AuthViewModel(this._authRepository) : super(const AuthState());

  final AuthRepository _authRepository;

  Future<void> restoreSession() async {
    state = state.copyWith(isInitializing: true, clearError: true);
    try {
      final saved = await _authRepository.getSavedSession();
      state = state.copyWith(
        isInitializing: false,
        session: saved,
        clearSession: saved == null,
      );
    } catch (e) {
      state = state.copyWith(
        isInitializing: false,
        clearSession: true,
        errorMessage: e.toString(),
      );
    }
  }

  Future<bool> signIn({
    required String email,
    required String password,
  }) async {
    state = state.copyWith(isSubmitting: true, clearError: true);
    try {
      final session = await _authRepository.signIn(
        email: email.trim(),
        password: password,
      );
      state = state.copyWith(
        isInitializing: false,
        isSubmitting: false,
        session: session,
      );
      return true;
    } catch (e) {
      state = state.copyWith(
        isSubmitting: false,
        errorMessage: e.toString(),
      );
      return false;
    }
  }

  Future<void> signOut() async {
    await _authRepository.signOut();
    state = state.copyWith(
      isInitializing: false,
      isSubmitting: false,
      clearSession: true,
      clearError: true,
    );
  }
}

final authViewModelProvider =
    StateNotifierProvider<AuthViewModel, AuthState>((ref) {
  final repo = ref.watch(authRepositoryProvider);
  final vm = AuthViewModel(repo);
  vm.restoreSession();
  return vm;
});
