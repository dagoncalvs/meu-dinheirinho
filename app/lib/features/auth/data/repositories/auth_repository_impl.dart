import 'package:fpdart/fpdart.dart';

import '../../../../core/error/exceptions.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/network/token_storage.dart';
import '../../../../core/typedefs.dart';
import '../../domain/entities/app_user.dart';
import '../../domain/entities/auth_session.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_remote_datasource.dart';

class AuthRepositoryImpl implements AuthRepository {
  AuthRepositoryImpl(this._remote, this._tokens);

  final AuthRemoteDataSource _remote;
  final TokenStorage _tokens;

  @override
  bool get hasStoredSession => _tokens.hasSession;

  @override
  ResultFuture<AuthSession> login({
    required String email,
    required String password,
  }) =>
      _authenticate(() => _remote.login(email, password));

  @override
  ResultFuture<AuthSession> register({
    required String name,
    required String email,
    required String password,
  }) =>
      _authenticate(() => _remote.register(name, email, password));

  Future<Either<Failure, AuthSession>> _authenticate(
    Future<AuthSession> Function() action,
  ) async {
    try {
      final session = await action();
      await _tokens.saveTokens(
        accessToken: session.accessToken,
        refreshToken: session.refreshToken,
      );
      await _tokens.saveProfile(
        email: session.user.email,
        name: session.user.name,
      );
      return Right(session);
    } on AppException catch (e) {
      return Left(mapExceptionToFailure(e));
    } catch (_) {
      return const Left(UnexpectedFailure());
    }
  }

  @override
  ResultFuture<AppUser> currentUser() async {
    if (!_tokens.hasSession) return const Left(AuthFailure());
    // Prefer the profile endpoint; if it isn't available yet, fall back to the
    // profile cached at login/registration so the session still restores.
    try {
      final user = await _remote.currentUser();
      await _tokens.saveProfile(email: user.email, name: user.name);
      return Right(user);
    } on AppException {
      return Right(AppUser(
        id: '',
        name: _tokens.profileName ?? '',
        email: _tokens.profileEmail ?? '',
      ));
    } catch (_) {
      return const Left(UnexpectedFailure());
    }
  }

  @override
  ResultVoid forgotPassword(String email) async {
    try {
      await _remote.forgotPassword(email);
      return const Right(null);
    } on AppException catch (e) {
      return Left(mapExceptionToFailure(e));
    } catch (_) {
      return const Left(UnexpectedFailure());
    }
  }

  @override
  ResultVoid changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    try {
      await _remote.changePassword(currentPassword, newPassword);
      return const Right(null);
    } on AppException catch (e) {
      return Left(mapExceptionToFailure(e));
    } catch (_) {
      return const Left(UnexpectedFailure());
    }
  }

  @override
  ResultVoid logout() async {
    await _remote.logout();
    await _tokens.clear();
    return const Right(null);
  }
}
