import 'package:bloc_lint/src/rules/rules.dart';
import 'package:test/test.dart';

import '../lint_test_helper.dart';

void main() {
  group(PreferBlocProvider, () {
    lintTest(
      'lints when Provider provides a Bloc',
      rule: PreferBlocProvider.new,
      path: 'main.dart',
      content: '''
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:provider/provider.dart';

void main() {
  Provider<CounterBloc>(
  ^^^^^^^^
    create: (_) => CounterBloc(),
  );
}
''',
    );

    lintTest(
      'lints when Provider provides a Cubit',
      rule: PreferBlocProvider.new,
      path: 'main.dart',
      content: '''
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:provider/provider.dart';

void main() {
  Provider<CounterCubit>(
  ^^^^^^^^
    create: (_) => CounterCubit(),
  );
}
''',
    );

    lintTest(
      'lints when Provider.value provides a Bloc',
      rule: PreferBlocProvider.new,
      path: 'main.dart',
      content: '''
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:provider/provider.dart';

void main() {
  Provider<CounterBloc>.value(value: CounterBloc());
  ^^^^^^^^
}
''',
    );

    lintTest(
      'does not lint when BlocProvider provides a Bloc',
      rule: PreferBlocProvider.new,
      path: 'main.dart',
      content: '''
import 'package:flutter_bloc/flutter_bloc.dart';

void main() {
  BlocProvider<CounterBloc>(
    create: (_) => CounterBloc(),
  );
}
''',
    );

    lintTest(
      'does not lint when Provider provides a non-bloc type',
      rule: PreferBlocProvider.new,
      path: 'main.dart',
      content: '''
import 'package:provider/provider.dart';

void main() {
  Provider<CounterRepository>(
    create: (_) => CounterRepository(),
  );
}
''',
    );
  });
}
