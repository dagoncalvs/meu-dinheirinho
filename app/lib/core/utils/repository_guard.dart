import 'package:fpdart/fpdart.dart';

import '../error/exceptions.dart';
import '../error/failures.dart';
import '../typedefs.dart';

/// Mixin providing a single try/catch wrapper for repository implementations,
/// converting [AppException]s into [Failure]s.
mixin RepositoryGuard {
  ResultFuture<T> guard<T>(Future<T> Function() action) async {
    try {
      return Right(await action());
    } on AppException catch (e) {
      return Left(mapExceptionToFailure(e));
    } catch (_) {
      return const Left(UnexpectedFailure());
    }
  }

  ResultVoid guardVoid(Future<void> Function() action) async {
    try {
      await action();
      return const Right(null);
    } on AppException catch (e) {
      return Left(mapExceptionToFailure(e));
    } catch (_) {
      return const Left(UnexpectedFailure());
    }
  }
}
