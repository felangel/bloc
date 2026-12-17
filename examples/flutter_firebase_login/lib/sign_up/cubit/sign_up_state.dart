part of 'sign_up_cubit.dart';

final class SignUpState extends Equatable {
  const SignUpState() : this._();

  const SignUpState._({
    this.email = const .pure(),
    this.password = const .pure(),
    this.confirmedPassword = const .pure(),
    this.status = .initial,
    this.errorMessage,
  });

  final Email email;
  final Password password;
  final ConfirmedPassword confirmedPassword;
  final FormzSubmissionStatus status;
  final String? errorMessage;

  SignUpState withEmail(String email) => SignUpState._(
    email: .dirty(email),
    password: password,
    confirmedPassword: confirmedPassword,
  );

  SignUpState withPassword(String password) => SignUpState._(
    email: email,
    password: .dirty(password),
    confirmedPassword: .dirty(
      password: password,
      value: confirmedPassword.value,
    ),
  );

  SignUpState withConfirmedPassword(String confirmedPassword) => SignUpState._(
    email: email,
    password: password,
    confirmedPassword: .dirty(
      password: password.value,
      value: confirmedPassword,
    ),
  );

  SignUpState withSubmissionInProgress() => SignUpState._(
    email: email,
    password: password,
    confirmedPassword: confirmedPassword,
    status: .inProgress,
  );

  SignUpState withSubmissionSuccess() => SignUpState._(
    email: email,
    password: password,
    confirmedPassword: confirmedPassword,
    status: .success,
  );

  SignUpState withSubmissionFailure([String? error]) => SignUpState._(
    email: email,
    password: password,
    confirmedPassword: confirmedPassword,
    status: .failure,
    errorMessage: error,
  );

  bool get isValid => Formz.validate([email, password, confirmedPassword]);

  @override
  List<Object?> get props => [
    email,
    password,
    confirmedPassword,
    status,
    errorMessage,
  ];
}
