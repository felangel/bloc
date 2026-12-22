import 'package:bloc_lint/bloc_lint.dart';

/// {@template prefer_context_select}
/// The prefer_context_select lint rule.
/// {@endtemplate}
class PreferContextSelect extends LintRule {
  /// {@macro prefer_context_select}
  PreferContextSelect([Severity? severity])
    : super(name: rule, severity: severity ?? Severity.warning);

  /// The name of the lint rule.
  static const rule = 'prefer_context_select';

  @override
  Listener create(LintContext context) => _Listener(context);
}

class _Listener extends Listener {
  _Listener(this.context);

  final LintContext context;

  @override
  void handleIdentifier(Token token, IdentifierContext _) {
    if (token.lexeme != 'watch') return;

    // context.watch
    final period = token.previous;
    if (period == null || period.type != TokenType.PERIOD) return;
    final target = period.previous;
    if (target == null || target.lexeme != 'context') return;

    // <MyBloc>
    final openAngle = token.next;
    if (openAngle == null || openAngle.type != TokenType.LT) return;
    final typeToken = openAngle.next;
    if (typeToken == null || !typeToken.isIdentifier) return;
    if (!typeToken.isBlocType) return;
    final closeAngle = typeToken.next;
    if (closeAngle == null || closeAngle.type != TokenType.GT) return;

    // ()
    final openParen = closeAngle.next;
    if (openParen == null || openParen.type != TokenType.OPEN_PAREN) return;
    final closeParen = openParen.next;
    if (closeParen == null || closeParen.type != TokenType.CLOSE_PAREN) return;

    // .state
    final statePeriod = closeParen.next;
    if (statePeriod == null || statePeriod.type != TokenType.PERIOD) return;
    final stateToken = statePeriod.next;
    if (stateToken == null || stateToken.lexeme != 'state') return;

    final afterState = stateToken.next;
    if (afterState == null) return;

    // Case 1: a property of the state is read directly.
    // e.g. context.watch<CounterBloc>().state.count
    if (afterState.isMemberAccess) {
      if (afterState.next?.isPropertyRead ?? false) {
        _report(target, token);
      }
      return;
    }

    // Case 2: the state is stored in a local variable that is only used to
    // read its properties.
    // e.g. final state = context.watch<CounterBloc>().state;
    //      return Text('${state.count}');
    if (afterState.type != TokenType.SEMICOLON) return;
    final assignment = target.previous;
    if (assignment == null || assignment.type != TokenType.EQ) return;
    final variable = assignment.previous;
    if (variable == null || !variable.isIdentifier) return;
    if (_onlyReadsProperties(variable.lexeme, afterState)) {
      _report(target, token);
    }
  }

  /// Whether every use of [name] after [start], up to the end of the enclosing
  /// block, is a property read such as `name.property`.
  bool _onlyReadsProperties(String name, Token start) {
    var depth = 0;
    var usages = 0;
    Token? current = start.next;
    while (current != null && !current.isEof) {
      // `${` in a string interpolation is closed by a regular `}`.
      if (current.type == TokenType.OPEN_CURLY_BRACKET ||
          current.type == TokenType.STRING_INTERPOLATION_EXPRESSION) {
        depth++;
      } else if (current.type == TokenType.CLOSE_CURLY_BRACKET) {
        if (depth == 0) break;
        depth--;
      } else if (current.lexeme == name && current.isIdentifier) {
        final previous = current.previous;
        // Skip `other.name`, which is a member of something else, and
        // `name: value`, which is a named argument label.
        if ((previous == null || !previous.isMemberAccess) &&
            !current.isNamedArgumentLabel) {
          final next = current.next;
          if (next == null || !next.isMemberAccess) return false;
          if (!(next.next?.isPropertyRead ?? false)) return false;
          usages++;
        }
      }
      current = current.next;
    }
    return usages > 0;
  }

  void _report(Token beginToken, Token endToken) {
    context.reportTokenRange(
      beginToken: beginToken,
      endToken: endToken,
      message: 'Prefer using context.select to watch part of the state.',
      hint:
          'Use context.select<Bloc, T>((bloc) => bloc.state.property) '
          'so the widget only rebuilds when the selected value changes.',
    );
  }
}

extension on Token {
  bool get isBlocType {
    return lexeme.endsWith('Bloc') || lexeme.endsWith('Cubit');
  }

  bool get isMemberAccess {
    return type == TokenType.PERIOD || type == TokenType.QUESTION_PERIOD;
  }

  /// Whether this token is the label of a named argument, e.g. `state` in
  /// `Details(state: value)`.
  bool get isNamedArgumentLabel {
    if (next?.type != TokenType.COLON) return false;
    final previous = this.previous;
    return previous != null &&
        (previous.type == TokenType.OPEN_PAREN ||
            previous.type == TokenType.COMMA);
  }

  /// Whether this token is the name of a property being read, as opposed to a
  /// method being called (e.g. `state.copyWith(...)` uses the whole state).
  bool get isPropertyRead {
    if (!isIdentifier) return false;
    final next = this.next;
    return next == null || next.type != TokenType.OPEN_PAREN;
  }
}
