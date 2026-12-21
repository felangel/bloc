import 'package:bloc_lint/bloc_lint.dart';

/// {@template prefer_bloc_provider}
/// The prefer_bloc_provider lint rule.
/// {@endtemplate}
class PreferBlocProvider extends LintRule {
  /// {@macro prefer_bloc_provider}
  PreferBlocProvider([Severity? severity])
    : super(name: rule, severity: severity ?? Severity.warning);

  /// The name of the lint rule.
  static const rule = 'prefer_bloc_provider';

  @override
  Listener create(LintContext context) => _Listener(context);
}

class _Listener extends Listener {
  _Listener(this.context);

  final LintContext context;

  @override
  void handleIdentifier(Token token, IdentifierContext _) {
    if (token.lexeme != 'Provider') return;

    // e.g. Provider<CounterBloc>(...) or Provider<CounterCubit>.value(...)
    final openBracketToken = token.next;
    if (openBracketToken == null) return;
    if (openBracketToken.type != TokenType.LT) return;

    final typeToken = openBracketToken.next;
    if (typeToken == null) return;
    if (typeToken.type != TokenType.IDENTIFIER) return;
    if (!typeToken.isBlocType) return;

    context.reportToken(
      token: token,
      message: 'Avoid using Provider to provide bloc instances.',
      hint: 'Prefer using BlocProvider instead.',
    );
  }
}

extension on Token {
  bool get isBlocType {
    return lexeme.endsWith('Bloc') || lexeme.endsWith('Cubit');
  }
}
