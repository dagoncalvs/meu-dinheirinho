import 'package:flutter_dotenv/flutter_dotenv.dart';

/// Central configuration. The API base URL is read from the `.env` file
/// (`API_BASE_URL=...`), loaded at startup in `main()`.
///
/// Resolution order:
///   1. `.env` (`API_BASE_URL`)
///   2. `--dart-define=API_BASE_URL=...` (build-time override, e.g. CI)
///   3. the default below
abstract final class AppConfig {
  static const String _dartDefine = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://localhost:3000',
  );

  static String get baseUrl {
    final fromEnv = dotenv.maybeGet('API_BASE_URL');
    if (fromEnv != null && fromEnv.isNotEmpty) return fromEnv;
    return _dartDefine;
  }

  /// Single flat timeout for network requests.
  static const Duration requestTimeout = Duration(seconds: 20);
}
