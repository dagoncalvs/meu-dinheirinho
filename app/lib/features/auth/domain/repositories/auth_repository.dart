import '../../../../core/typedefs.dart';
import '../entities/app_user.dart';
import '../entities/auth_session.dart';

/// Contract for authentication. Lives in domain — no Flutter/http imports.
abstract interface class AuthRepository {
  ResultFuture<AuthSession> login({
    required String email,
    required String password,
  });

  ResultFuture<AuthSession> register({
    required String name,
    required String email,
    required String password,
  });

  /// Sends a password-reset link to [email].
  ResultVoid forgotPassword(String email);

  ResultVoid changePassword({
    required String currentPassword,
    required String newPassword,
  });

  /// Fetches the current responsible profile (used to restore a session).
  ResultFuture<AppUser> currentUser();

  /// Clears the stored session locally.
  ResultVoid logout();

  /// Whether a token is currently stored (synchronous, from cache).
  bool get hasStoredSession;
}
