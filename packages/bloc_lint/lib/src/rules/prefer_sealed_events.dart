import 'package:bloc_lint/bloc_lint.dart';
import 'package:bloc_lint/src/string_case.dart';
import 'package:path/path.dart' as path;

/// {@template prefer_sealed_events}
/// The prefer_sealed_events lint rule.
/// {@endtemplate}
class PreferSealedEvents extends LintRule {
  /// {@macro prefer_sealed_events}
  PreferSealedEvents([Severity? severity])
    : super(name: rule, severity: severity ?? Severity.info);

  /// The name of the lint rule.
  static const rule = 'prefer_sealed_events';

  @override
  Listener create(LintContext context) => _Listener(context);
}

class _ClassInfo {
  _ClassInfo({
    required this.name,
    required this.isSealed,
    required this.isFinal,
    required this.supertypes,
    required this.eventType,
  });

  final Token name;
  final bool isSealed;
  final bool isFinal;
  final List<String> supertypes;
  final String? eventType;
}

class _Listener extends Listener {
  _Listener(this.context);

  static const _blocs = {'Bloc', 'HydratedBloc', 'ReplayBloc'};

  final LintContext context;
  final _classes = <_ClassInfo>[];

  @override
  void beginClassDeclaration(
    Token begin,
    Token? abstractToken,
    Token? sealedToken,
    Token? baseToken,
    Token? interfaceToken,
    Token? finalToken,
    Token? augmentToken,
    Token? mixinToken,
    Token name,
  ) {
    final supertypes = <String>[];
    String? eventType;
    var depth = 0;
    var expectsType = false;
    var isExtends = false;
    var isList = false;

    for (var t = name.next; t != null && !t.isEof; t = t.next) {
      final lexeme = t.lexeme;
      if (lexeme == '{' || lexeme == ';' || lexeme == '=') break;
      if (lexeme == '<') {
        depth++;
      } else if (t.type == TokenType.GT) {
        depth--;
      } else if (t.type == TokenType.GT_GT) {
        depth -= 2;
      } else if (t.type == TokenType.GT_GT_GT) {
        depth -= 3;
      } else if (depth == 0) {
        if (lexeme == 'extends') {
          expectsType = true;
          isExtends = true;
          isList = false;
        } else if (lexeme == 'implements' || lexeme == 'with') {
          expectsType = true;
          isExtends = false;
          isList = true;
        } else if (lexeme == ',' && isList) {
          expectsType = true;
        } else if (expectsType && t.isIdentifier) {
          expectsType = false;
          supertypes.add(lexeme);
          final typeArgument = t.next;
          if (isExtends &&
              _blocs.contains(lexeme) &&
              typeArgument?.lexeme == '<' &&
              (typeArgument?.next?.isIdentifier ?? false)) {
            eventType = typeArgument!.next!.lexeme;
          }
        }
      }
    }

    _classes.add(
      _ClassInfo(
        name: name,
        isSealed: sealedToken != null,
        isFinal: finalToken != null,
        supertypes: supertypes,
        eventType: eventType,
      ),
    );
  }

  @override
  void endCompilationUnit(int count, Token token) {
    final fileName = path.basenameWithoutExtension(
      context.document.uri.toString(),
    );
    final eventTypes = {
      for (final info in _classes)
        if (info.eventType != null) info.eventType!,
      // Events are commonly declared in a `*_event.dart` part file.
      if (fileName.endsWith('_event'))
        for (final info in _classes)
          if (info.name.lexeme.toSnakeCase() == fileName) info.name.lexeme,
    };
    if (eventTypes.isEmpty) return;

    final events = <String>{};
    for (final info in _classes) {
      if (!eventTypes.contains(info.name.lexeme)) continue;
      events.add(info.name.lexeme);
      if (info.isSealed) continue;
      context.reportToken(
        token: info.name,
        message: 'Prefer sealed bloc events.',
        hint: 'Prefer declaring ${info.name.lexeme} as a sealed class.',
      );
    }

    // Collect (transitive) subclasses declared in the same file.
    var changed = true;
    final reported = <Token>{};
    while (changed) {
      changed = false;
      for (final info in _classes) {
        if (events.contains(info.name.lexeme)) continue;
        if (!info.supertypes.any(events.contains)) continue;
        events.add(info.name.lexeme);
        changed = true;
        if (info.isFinal || info.isSealed || !reported.add(info.name)) continue;
        context.reportToken(
          token: info.name,
          message: 'Prefer final bloc event subclasses.',
          hint: 'Prefer declaring ${info.name.lexeme} as a final class.',
        );
      }
    }
  }
}
