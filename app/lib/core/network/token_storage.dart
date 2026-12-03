import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Persists the responsible's auth tokens in the platform secure storage
/// (Keychain / Keystore). Tokens are NEVER kept in SharedPreferences or plain
/// text.
class TokenStorage {
  TokenStorage(this._storage);

  final FlutterSecureStorage _storage;

  static const _kAccess = 'md_access_token';
  static const _kRefresh = 'md_refresh_token';
  static const _kEmail = 'md_profile_email';
  static const _kName = 'md_profile_name';

  // In-memory cache so the hot path (adding the Bearer header) is synchronous
  // after the first read.
  String? _accessCache;
  String? _refreshCache;
  String? _emailCache;
  String? _nameCache;
  bool _hydrated = false;

  /// Loads tokens/profile from secure storage into the in-memory cache. Call
  /// once at startup before the first authenticated request.
  Future<void> hydrate() async {
    _accessCache = await _storage.read(key: _kAccess);
    _refreshCache = await _storage.read(key: _kRefresh);
    _emailCache = await _storage.read(key: _kEmail);
    _nameCache = await _storage.read(key: _kName);
    _hydrated = true;
  }

  bool get isHydrated => _hydrated;

  String? get accessToken => _accessCache;
  String? get refreshToken => _refreshCache;
  bool get hasSession => (_accessCache ?? '').isNotEmpty;

  /// The API's login response carries no profile, so we cache what we know
  /// (the email typed at login; the name when it comes from registration).
  String? get profileEmail => _emailCache;
  String? get profileName => _nameCache;

  Future<void> saveTokens({
    required String accessToken,
    String? refreshToken,
  }) async {
    _accessCache = accessToken;
    await _storage.write(key: _kAccess, value: accessToken);
    if (refreshToken != null) {
      _refreshCache = refreshToken;
      await _storage.write(key: _kRefresh, value: refreshToken);
    }
    _hydrated = true;
  }

  Future<void> saveProfile({String? email, String? name}) async {
    if (email != null && email.isNotEmpty) {
      _emailCache = email;
      await _storage.write(key: _kEmail, value: email);
    }
    if (name != null && name.isNotEmpty) {
      _nameCache = name;
      await _storage.write(key: _kName, value: name);
    }
  }

  Future<void> clear() async {
    _accessCache = null;
    _refreshCache = null;
    _emailCache = null;
    _nameCache = null;
    await _storage.delete(key: _kAccess);
    await _storage.delete(key: _kRefresh);
    await _storage.delete(key: _kEmail);
    await _storage.delete(key: _kName);
  }
}
