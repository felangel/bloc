part of 'app_bloc.dart';

enum AppStatus { authenticated, unauthenticated }

final class AppState extends Equatable {
  const AppState({User user = .empty})
    : this._(
        status: user == .empty ? .unauthenticated : .authenticated,
        user: user,
      );

  const AppState._({required this.status, this.user = .empty});

  final AppStatus status;
  final User user;

  @override
  List<Object> get props => [status, user];
}
