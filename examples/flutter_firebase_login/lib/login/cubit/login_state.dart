part of 'login_cubit.dart';

final class LoginState extends Equatable {
  const LoginState() : this._();

  const LoginState._({
    this.email = const .pure(),
    this.password = const .pure(),
    this.status = .initial,
    this.errorMessage,
  });

  LoginState withEmail(String email) {
    return LoginState._(email: .dirty(email), password: password);
  }

  LoginState withPassword(String password) {
    return LoginState._(email: email, password: .dirty(password));
  }

  LoginState withSubmissionInProgress() => LoginState._(
    email: email,
    password: password,
    status: .inProgress,
  );

  LoginState withSubmissionSuccess() => LoginState._(
    email: email,
    password: password,
    status: .success,
  );

  LoginState withSubmissionFailure([String? error]) => LoginState._(
    email: email,
    password: password,
    status: .failure,
    errorMessage: error,
  );

  final Email email;
  final Password password;
  final FormzSubmissionStatus status;
  final String? errorMessage;

  bool get isValid => Formz.validate([email, password]);

  @override
  List<Object?> get props => [email, password, status, errorMessage];
}
