import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/di/injector.dart';
import '../../../../core/network/api_client.dart';
import '../../domain/entities/app_user.dart';
import '../../domain/repositories/auth_repository.dart';
import '../../domain/usecases/auth_usecases.dart';

/// Coarse authentication status used by the router guard.
enum AuthStatus { unknown, authenticated, unauthenticated }

class AuthState {
  const AuthState({required this.status, this.user});

  final AuthStatus status;
  final AppUser? user;

  bool get isAuthenticated => status == AuthStatus.authenticated;
  bool get isResolved => status != AuthStatus.unknown;

  static const unknown = AuthState(status: AuthStatus.unknown);
  static const unauthenticated = AuthState(status: AuthStatus.unauthenticated);
}

/// Single source of truth for the session. Reads usecases from get_it and
/// exposes state for the presentation layer + the go_router guard.
class AuthController extends Notifier<AuthState> {
  late final Login _login = sl();
  late final Register _register = sl();
  late final Logout _logout = sl();
  late final GetCurrentUser _getCurrentUser = sl();
  late final AuthRepository _repo = sl();

  @override
  AuthState build() {
    // The ApiClient calls this when a token refresh fails for good.
    sl<ApiClient>().onSessionExpired = _onSessionExpired;
    // Defer so state is mutated AFTER build returns (Riverpod forbids mutating
    // during build; otherwise the no-token path would be dropped and the
    // splash would stay stuck on `unknown`).
    Future.microtask(_bootstrap);
    return AuthState.unknown;
  }

  /// Decides the initial status from stored tokens. If a token exists we
  /// validate it by fetching the profile; on failure we sign out.
  Future<void> _bootstrap() async {
    if (!_repo.hasStoredSession) {
      state = AuthState.unauthenticated;
      return;
    }
    final result = await _getCurrentUser();
    state = result.fold(
      // Keep the user signed in on transient (e.g. network) errors; a real
      // 401 would have already triggered [_onSessionExpired] via ApiClient.
      (_) => const AuthState(status: AuthStatus.authenticated),
      (user) => AuthState(status: AuthStatus.authenticated, user: user),
    );
  }

  /// Returns an error message on failure, or null on success.
  Future<String?> login(String email, String password) async {
    state = AuthState.unknown;
    final result = await _login(LoginParams(email: email, password: password));
    return result.fold(
      (failure) {
        state = AuthState.unauthenticated;
        return failure.message;
      },
      (session) {
        state = AuthState(status: AuthStatus.authenticated, user: session.user);
        return null;
      },
    );
  }

  Future<String?> register(String name, String email, String password) async {
    state = AuthState.unknown;
    final result = await _register(
      RegisterParams(name: name, email: email, password: password),
    );
    return result.fold(
      (failure) {
        state = AuthState.unauthenticated;
        return failure.message;
      },
      (session) {
        state = AuthState(status: AuthStatus.authenticated, user: session.user);
        return null;
      },
    );
  }

  Future<void> logout() async {
    await _logout();
    state = AuthState.unauthenticated;
  }

  void _onSessionExpired() => state = AuthState.unauthenticated;
}

final authControllerProvider =
    NotifierProvider<AuthController, AuthState>(AuthController.new);
