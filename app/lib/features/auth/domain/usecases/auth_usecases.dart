import '../../../../core/typedefs.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/app_user.dart';
import '../entities/auth_session.dart';
import '../repositories/auth_repository.dart';

class LoginParams {
  const LoginParams({required this.email, required this.password});
  final String email;
  final String password;
}

class Login implements UseCase<AuthSession, LoginParams> {
  const Login(this._repo);
  final AuthRepository _repo;

  @override
  ResultFuture<AuthSession> call(LoginParams params) =>
      _repo.login(email: params.email, password: params.password);
}

class RegisterParams {
  const RegisterParams({
    required this.name,
    required this.email,
    required this.password,
  });
  final String name;
  final String email;
  final String password;
}

class Register implements UseCase<AuthSession, RegisterParams> {
  const Register(this._repo);
  final AuthRepository _repo;

  @override
  ResultFuture<AuthSession> call(RegisterParams params) => _repo.register(
        name: params.name,
        email: params.email,
        password: params.password,
      );
}

class ForgotPassword implements UseCase<void, String> {
  const ForgotPassword(this._repo);
  final AuthRepository _repo;

  @override
  ResultVoid call(String email) => _repo.forgotPassword(email);
}

class ChangePasswordParams {
  const ChangePasswordParams({
    required this.currentPassword,
    required this.newPassword,
  });
  final String currentPassword;
  final String newPassword;
}

class ChangePassword implements UseCase<void, ChangePasswordParams> {
  const ChangePassword(this._repo);
  final AuthRepository _repo;

  @override
  ResultVoid call(ChangePasswordParams params) => _repo.changePassword(
        currentPassword: params.currentPassword,
        newPassword: params.newPassword,
      );
}

class GetCurrentUser implements UseCaseNoParams<AppUser> {
  const GetCurrentUser(this._repo);
  final AuthRepository _repo;

  @override
  ResultFuture<AppUser> call() => _repo.currentUser();
}

class Logout implements UseCaseNoParams<void> {
  const Logout(this._repo);
  final AuthRepository _repo;

  @override
  ResultVoid call() => _repo.logout();
}
