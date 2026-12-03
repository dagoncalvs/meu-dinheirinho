import '../typedefs.dart';

/// A usecase that returns [T] given [Params].
abstract interface class UseCase<T, Params> {
  ResultFuture<T> call(Params params);
}

/// A usecase that takes no parameters.
abstract interface class UseCaseNoParams<T> {
  ResultFuture<T> call();
}

/// Marker for usecases that take no meaningful parameters.
class NoParams {
  const NoParams();
}
