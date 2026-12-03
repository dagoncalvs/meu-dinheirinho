import '../../../../core/typedefs.dart';
import '../../domain/entities/auth_session.dart';
import 'app_user_model.dart';

/// JSON mapping for [AuthSession]. The real `POST /auth/login` returns only
/// `{ accessToken, refreshToken }` — no user object — so the profile is built
/// from the email typed by the user.
class AuthSessionModel extends AuthSession {
  const AuthSessionModel({
    required super.accessToken,
    required super.refreshToken,
    required super.user,
  });

  /// Builds a session from the tokens payload plus the known [email].
  factory AuthSessionModel.fromTokens(DataMap json, {required String email}) {
    return AuthSessionModel(
      accessToken: (json['accessToken'] ?? json['token'] ?? '').toString(),
      refreshToken: json['refreshToken']?.toString(),
      user: AppUserModel(id: '', name: '', email: email),
    );
  }
}
