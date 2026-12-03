import 'app_user.dart';

/// Result of a successful authentication: the tokens plus the user profile.
class AuthSession {
  const AuthSession({
    required this.accessToken,
    required this.refreshToken,
    required this.user,
  });

  final String accessToken;
  final String? refreshToken;
  final AppUser user;
}
