import '../../../../core/error/exceptions.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/network/api_endpoints.dart';
import '../../../../core/typedefs.dart';
import '../models/app_user_model.dart';
import '../models/auth_session_model.dart';

/// Talks to the auth endpoints via [ApiClient], following the real contract:
///  - `POST /auth/login`     → { accessToken, refreshToken }
///  - `POST /auth/registrar` → { id, email, nome }  (does NOT return tokens)
///  - `POST /auth/logout`
///
/// [currentUser], [forgotPassword] and [changePassword] target endpoints that
/// are still pending on the backend (see MISSING_ENDPOINTS.md).
abstract interface class AuthRemoteDataSource {
  Future<AuthSessionModel> login(String email, String password);
  Future<AuthSessionModel> register(String name, String email, String password);
  Future<void> logout();
  Future<AppUserModel> currentUser();
  Future<void> forgotPassword(String email);
  Future<void> changePassword(String currentPassword, String newPassword);
}

class AuthRemoteDataSourceImpl implements AuthRemoteDataSource {
  AuthRemoteDataSourceImpl(this._client);

  final ApiClient _client;

  @override
  Future<AuthSessionModel> login(String email, String password) async {
    final data = await _client.post(
      ApiEndpoints.login,
      body: {'email': email, 'senha': password},
    );
    if (data is! DataMap) throw const ParsingException();
    final session = AuthSessionModel.fromTokens(data, email: email);
    if (session.accessToken.isEmpty) {
      throw const ServerException('Não foi possível autenticar.');
    }
    return session;
  }

  @override
  Future<AuthSessionModel> register(
      String name, String email, String password) async {
    // Registration returns the profile but no tokens — log in right after so
    // the user lands authenticated, matching the UX.
    final created = await _client.post(
      ApiEndpoints.register,
      body: {'nome': name, 'email': email, 'senha': password},
    );
    final user = created is DataMap
        ? AppUserModel.fromJson(created)
        : AppUserModel(id: '', name: name, email: email);

    final loginData = await _client.post(
      ApiEndpoints.login,
      body: {'email': email, 'senha': password},
    );
    if (loginData is! DataMap) throw const ParsingException();
    final tokens = AuthSessionModel.fromTokens(loginData, email: email);
    if (tokens.accessToken.isEmpty) {
      throw const ServerException('Conta criada, mas não foi possível entrar.');
    }
    return AuthSessionModel(
      accessToken: tokens.accessToken,
      refreshToken: tokens.refreshToken,
      user: user,
    );
  }

  @override
  Future<void> logout() async {
    // Best-effort server-side revoke; ignore errors so local logout always
    // succeeds.
    try {
      await _client.post(ApiEndpoints.logout);
    } on AppException {
      // ignored — tokens are cleared locally regardless.
    }
  }

  @override
  Future<AppUserModel> currentUser() async {
    final data = await _client.get(ApiEndpoints.me);
    if (data is! DataMap) throw const ParsingException();
    final userJson = (data['usuario'] ?? data['responsavel'] ?? data);
    return AppUserModel.fromJson(userJson as DataMap);
  }

  @override
  Future<void> forgotPassword(String email) =>
      _client.post(ApiEndpoints.forgotPassword, body: {'email': email});

  @override
  Future<void> changePassword(String currentPassword, String newPassword) =>
      _client.patch(ApiEndpoints.changePassword, body: {
        'senhaAtual': currentPassword,
        'novaSenha': newPassword,
      });
}
