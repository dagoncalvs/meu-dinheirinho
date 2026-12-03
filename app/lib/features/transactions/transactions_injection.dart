import 'package:get_it/get_it.dart';

import 'data/datasources/transactions_remote_datasource.dart';
import 'data/repositories/transactions_repository_impl.dart';
import 'domain/repositories/transactions_repository.dart';
import 'domain/usecases/transactions_usecases.dart';

void registerTransactionsDependencies(GetIt sl) {
  sl
    ..registerLazySingleton<TransactionsRemoteDataSource>(
      () => TransactionsRemoteDataSourceImpl(sl()),
    )
    ..registerLazySingleton<TransactionsRepository>(
      () => TransactionsRepositoryImpl(sl()),
    )
    ..registerFactory(() => GetTransactions(sl()))
    ..registerFactory(() => Deposit(sl()))
    ..registerFactory(() => RegisterExpense(sl()));
}
