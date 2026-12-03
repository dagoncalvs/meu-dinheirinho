import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../config/app_config.dart';
import '../error/exceptions.dart';
import 'api_endpoints.dart';
import 'token_storage.dart';

/// HTTP verbs supported by [ApiClient].
enum _Method { get, post, put, patch, delete }

/// A thin wrapper over `package:http` that:
///  - prefixes every path with [AppConfig.baseUrl];
///  - injects `Authorization: Bearer <accessToken>` automatically;
///  - on 401, tries to refresh the token once and replays the request;
///  - decodes JSON and maps transport/HTTP errors to [AppException]s.
///
/// It intentionally knows nothing about entities — datasources parse the
/// decoded maps into models.
class ApiClient {
  ApiClient({
    required http.Client httpClient,
    required TokenStorage tokenStorage,
  })  : _http = httpClient,
        _tokens = tokenStorage;

  final http.Client _http;
  final TokenStorage _tokens;

  /// Invoked when refreshing the session definitively fails. The auth layer
  /// registers a callback here to clear state and route back to login.
  void Function()? onSessionExpired;

  // Guards against several concurrent 401s all firing refresh at once.
  Future<bool>? _ongoingRefresh;

  Future<dynamic> get(String path, {Map<String, String>? query}) =>
      _send(_Method.get, path, query: query);

  Future<dynamic> post(String path, {Object? body}) =>
      _send(_Method.post, path, body: body);

  Future<dynamic> put(String path, {Object? body}) =>
      _send(_Method.put, path, body: body);

  Future<dynamic> patch(String path, {Object? body}) =>
      _send(_Method.patch, path, body: body);

  Future<dynamic> delete(String path, {Object? body}) =>
      _send(_Method.delete, path, body: body);

  Future<dynamic> _send(
    _Method method,
    String path, {
    Object? body,
    Map<String, String>? query,
    bool isRetry = false,
  }) async {
    final uri = _buildUri(path, query);
    try {
      final response = await _dispatch(method, uri, body).timeout(
        AppConfig.requestTimeout,
      );

      // Try one silent refresh + replay on 401 for authenticated calls.
      if (response.statusCode == 401 && !isRetry && !_isAuthPath(path)) {
        final refreshed = await _refreshToken();
        if (refreshed) {
          return _send(method, path, body: body, query: query, isRetry: true);
        }
        _tokens.clear();
        onSessionExpired?.call();
        throw const UnauthorizedException();
      }

      return _decode(response);
    } on TimeoutException {
      throw const NetworkException('Tempo de conexão esgotado.');
    } on http.ClientException {
      throw const NetworkException();
    } on FormatException {
      throw const ParsingException();
    }
  }

  Future<http.Response> _dispatch(_Method method, Uri uri, Object? body) {
    final headers = _headers();
    final encoded = body == null ? null : jsonEncode(body);
    return switch (method) {
      _Method.get => _http.get(uri, headers: headers),
      _Method.post => _http.post(uri, headers: headers, body: encoded),
      _Method.put => _http.put(uri, headers: headers, body: encoded),
      _Method.patch => _http.patch(uri, headers: headers, body: encoded),
      _Method.delete => _http.delete(uri, headers: headers, body: encoded),
    };
  }

  Map<String, String> _headers() {
    final headers = <String, String>{
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    };
    final token = _tokens.accessToken;
    if (token != null && token.isNotEmpty) {
      headers['Authorization'] = 'Bearer $token';
    }
    return headers;
  }

  Uri _buildUri(String path, Map<String, String>? query) {
    final base = Uri.parse('${AppConfig.baseUrl}$path');
    if (query == null || query.isEmpty) return base;
    return base.replace(queryParameters: {...base.queryParameters, ...query});
  }

  bool _isAuthPath(String path) =>
      path == ApiEndpoints.login ||
      path == ApiEndpoints.register ||
      path == ApiEndpoints.refresh ||
      path == ApiEndpoints.forgotPassword;

  /// Attempts to renew the access token using the stored refresh token.
  /// Concurrent callers share the same in-flight refresh future.
  Future<bool> _refreshToken() {
    return _ongoingRefresh ??= _doRefresh().whenComplete(() {
      _ongoingRefresh = null;
    });
  }

  Future<bool> _doRefresh() async {
    final refreshToken = _tokens.refreshToken;
    if (refreshToken == null || refreshToken.isEmpty) return false;
    try {
      final response = await _http
          .post(
            _buildUri(ApiEndpoints.refresh, null),
            headers: {
              'Content-Type': 'application/json',
              'Accept': 'application/json',
            },
            body: jsonEncode({'refreshToken': refreshToken}),
          )
          .timeout(AppConfig.requestTimeout);
      if (response.statusCode < 200 || response.statusCode >= 300) return false;
      final data = jsonDecode(response.body);
      if (data is! Map<String, dynamic>) return false;
      final newAccess = (data['accessToken'] ?? data['token']) as String?;
      if (newAccess == null || newAccess.isEmpty) return false;
      await _tokens.saveTokens(
        accessToken: newAccess,
        refreshToken: data['refreshToken'] as String?,
      );
      return true;
    } catch (_) {
      return false;
    }
  }

  /// Decodes a successful response body, or throws the mapped exception.
  dynamic _decode(http.Response response) {
    final code = response.statusCode;
    final bodyText = response.body;

    if (code >= 200 && code < 300) {
      if (bodyText.isEmpty) return null;
      try {
        return jsonDecode(bodyText);
      } on FormatException {
        throw const ParsingException();
      }
    }

    // Error path — try to surface the server's message.
    final message = _extractServerMessage(bodyText);
    if (code == 401) {
      throw UnauthorizedException(message ?? 'Sessão expirada.');
    }
    throw ServerException(
      message ?? 'Erro no servidor ($code).',
      statusCode: code,
    );
  }

  String? _extractServerMessage(String body) {
    if (body.isEmpty) return null;
    try {
      final decoded = jsonDecode(body);
      if (decoded is Map<String, dynamic>) {
        final msg = decoded['message'] ?? decoded['error'] ?? decoded['erro'];
        if (msg is String && msg.isNotEmpty) return msg;
        if (msg is List && msg.isNotEmpty) return msg.first.toString();
      }
    } catch (_) {
      // Non-JSON error body — ignore.
    }
    return null;
  }
}
