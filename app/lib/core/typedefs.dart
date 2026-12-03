import 'package:fpdart/fpdart.dart';

import 'error/failures.dart';

/// Standard async repository result: a [Failure] on the left, a value on the right.
typedef ResultFuture<T> = Future<Either<Failure, T>>;

/// Result for operations that return no payload on success.
typedef ResultVoid = Future<Either<Failure, void>>;

/// Convenience alias for a decoded JSON object.
typedef DataMap = Map<String, dynamic>;
