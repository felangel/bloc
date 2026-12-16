import 'package:bloc_lint/bloc_lint.dart';

/// {@template avoid_context_read_in_build}
/// The avoid_context_read_in_build lint rule.
/// {@endtemplate}
class AvoidContextReadInBuild extends LintRule {
  /// {@macro avoid_context_read_in_build}
  AvoidContextReadInBuild([Severity? severity])
    : super(name: rule, severity: severity ?? Severity.warning);

  /// The name of the lint rule.
  static const rule = 'avoid_context_read_in_build';

  @override
  Listener create(LintContext context) => _Listener(context);
}

class _Listener extends Listener {
  _Listener(this.context);

  final LintContext context;

  /// Whether the listener is currently inside a `build` method.
  var _isInBuild = false;

  /// The number of enclosing closures and local functions within `build`.
  var _closureDepth = 0;

  @override
  void beginMethod(
    DeclarationKind declarationKind,
    Token? augmentToken,
    Token? externalToken,
    Token? staticToken,
    Token? covariantToken,
    Token? varFinalOrConst,
    Token? getOrSet,
    Token name,
    String? enclosingDeclarationName,
  ) {
    _closureDepth = 0;
    _isInBuild =
        name.lexeme == 'build' && getOrSet == null && staticToken == null;
  }

  @override
  void endMember() {
    _isInBuild = false;
    _closureDepth = 0;
  }

  @override
  void beginFunctionExpression(Token token) => _closureDepth++;

  @override
  void endFunctionExpression(Token beginToken, Token endToken) =>
      _closureDepth--;

  @override
  void beginLocalFunctionDeclaration(Token token) => _closureDepth++;

  @override
  void endLocalFunctionDeclaration(Token endToken) => _closureDepth--;

  @override
  void handleIdentifier(Token token, IdentifierContext _) {
    if (!_isInBuild || _closureDepth > 0) return;
    if (token.lexeme != 'read') return;

    final prev = token.previous;
    if (prev == null || prev.type != TokenType.PERIOD) return;

    final target = prev.previous;
    if (target == null || target.lexeme != 'context') return;

    context.reportTokenRange(
      beginToken: target,
      endToken: token,
      message: 'Avoid using context.read in the build method.',
      hint: '''
Prefer using context.watch or context.select to react to changes.
If you only need the instance in a callback, call context.read inside the callback.''',
    );
  }
}
