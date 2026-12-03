import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:get_it/get_it.dart';
import 'package:http/http.dart' as http;

import '../../features/auth/auth_injection.dart';
import '../../features/children/children_injection.dart';
import '../../features/devices/devices_injection.dart';
import '../../features/goals/goals_injection.dart';
import '../../features/pix/pix_injection.dart';
import '../../features/quiz/quiz_injection.dart';
import '../../features/tasks/tasks_injection.dart';
import '../../features/transactions/transactions_injection.dart';
import '../network/api_client.dart';
import '../network/token_storage.dart';

/// Global service locator. `get_it` owns the low layers (ApiClient,
/// datasources, repositories, usecases) as singletons; Riverpod owns
/// presentation state and reads usecases from here.
final GetIt sl = GetIt.instance;

/// Registers core infrastructure and every feature's dependencies, then
/// hydrates the stored session. Call once from `main()` before `runApp`.
Future<void> configureDependencies() async {
  // ---- Core / infrastructure ----
  sl.registerLazySingleton<http.Client>(() => http.Client());
  sl.registerLazySingleton<FlutterSecureStorage>(
    () => const FlutterSecureStorage(
      aOptions: AndroidOptions(encryptedSharedPreferences: true),
    ),
  );
  sl.registerLazySingleton<TokenStorage>(() => TokenStorage(sl()));
  sl.registerLazySingleton<ApiClient>(
    () => ApiClient(httpClient: sl(), tokenStorage: sl()),
  );

  // ---- Features ----
  // Each feature exposes a `registerXxxDependencies(sl)` function that is
  // invoked here as the feature is built out (auth, children, tasks, ...).
  registerFeatureDependencies();

  // Load any persisted tokens into memory before the first request.
  await sl<TokenStorage>().hydrate();
}

/// Aggregates per-feature registrations. Populated incrementally per milestone.
void registerFeatureDependencies() {
  registerAuthDependencies(sl); // M3
  registerChildrenDependencies(sl); // M4
  registerTasksDependencies(sl); // M5
  registerGoalsDependencies(sl); // M5
  registerTransactionsDependencies(sl); // M6
  registerDevicesDependencies(sl); // M7
  registerQuizDependencies(sl); // M7
  registerPixDependencies(sl); // M8
}
