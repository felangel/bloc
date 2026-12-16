import 'package:bloc_lint/src/rules/rules.dart';
import 'package:test/test.dart';

import '../lint_test_helper.dart';

void main() {
  group(PreferSealedEvents, () {
    lintTest(
      'lints when events are not sealed and subclasses are not final',
      rule: PreferSealedEvents.new,
      path: 'counter_bloc.dart',
      content: '''
import 'package:bloc/bloc.dart';

abstract class CounterEvent {
               ^^^^^^^^^^^^
  const CounterEvent();
}

class CounterIncremented extends CounterEvent {
      ^^^^^^^^^^^^^^^^^^
  const CounterIncremented();
}

class CounterBloc extends Bloc<CounterEvent, int> {
  CounterBloc() : super(0);
}
''',
    );

    lintTest(
      'lints when subclass implements the event',
      rule: PreferSealedEvents.new,
      path: 'counter_bloc.dart',
      content: '''
import 'package:bloc/bloc.dart';

sealed class CounterEvent {}

class CounterReset implements CounterEvent {}
      ^^^^^^^^^^^^

class CounterBloc extends Bloc<CounterEvent, int> {
  CounterBloc() : super(0);
}
''',
    );

    lintTest(
      'lints subclass with nested generic supertype',
      rule: PreferSealedEvents.new,
      path: 'counter_bloc.dart',
      content: '''
import 'package:bloc/bloc.dart';

sealed class CounterEvent {}

class Foo<T> {}

class CounterReset extends Foo<List<int>> implements CounterEvent {}
      ^^^^^^^^^^^^

class CounterBloc extends Bloc<CounterEvent, int> {
  CounterBloc() : super(0);
}
''',
    );

    lintTest(
      'lints when the bloc has nested generic type parameters',
      rule: PreferSealedEvents.new,
      path: 'counter_bloc.dart',
      content: '''
import 'package:bloc/bloc.dart';

class CounterEvent {}
      ^^^^^^^^^^^^

class CounterBloc<T extends List<Object>> extends Bloc<CounterEvent, int> {
  CounterBloc() : super(0);
}
''',
    );

    lintTest(
      'lints transitive non-final subclasses',
      rule: PreferSealedEvents.new,
      path: 'counter_bloc.dart',
      content: '''
import 'package:bloc/bloc.dart';

sealed class CounterEvent {}

sealed class CounterChanged extends CounterEvent {}

class CounterIncremented extends CounterChanged {}
      ^^^^^^^^^^^^^^^^^^

class CounterBloc extends Bloc<CounterEvent, int> {
  CounterBloc() : super(0);
}
''',
    );

    lintTest(
      'lints HydratedBloc events',
      rule: PreferSealedEvents.new,
      path: 'counter_bloc.dart',
      content: '''
import 'package:hydrated_bloc/hydrated_bloc.dart';

class CounterEvent {}
      ^^^^^^^^^^^^

class CounterBloc extends HydratedBloc<CounterEvent, int> {
  CounterBloc() : super(0);
}
''',
    );

    lintTest(
      'lints events declared in an event part file',
      rule: PreferSealedEvents.new,
      path: 'counter_event.dart',
      content: '''
part of 'counter_bloc.dart';

abstract class CounterEvent {}
               ^^^^^^^^^^^^

class CounterIncremented extends CounterEvent {}
      ^^^^^^^^^^^^^^^^^^

final class CounterDecremented extends CounterEvent {}

class Unrelated {}
''',
    );

    lintTest(
      'does not lint sealed events in an event part file',
      rule: PreferSealedEvents.new,
      path: 'counter_event.dart',
      content: '''
part of 'counter_bloc.dart';

sealed class CounterEvent {}

final class CounterIncremented extends CounterEvent {}
''',
    );

    lintTest(
      'does not lint sealed events with final subclasses',
      rule: PreferSealedEvents.new,
      path: 'counter_bloc.dart',
      content: '''
import 'package:bloc/bloc.dart';

sealed class CounterEvent {
  const CounterEvent();
}

final class CounterIncremented extends CounterEvent {
  const CounterIncremented();
}

class CounterBloc extends Bloc<CounterEvent, int> {
  CounterBloc() : super(0);
}
''',
    );

    lintTest(
      'does not lint when the event type is declared elsewhere',
      rule: PreferSealedEvents.new,
      path: 'counter_bloc.dart',
      content: '''
import 'package:bloc/bloc.dart';
import 'counter_event.dart';

class CounterBloc extends Bloc<CounterEvent, int> {
  CounterBloc() : super(0);
}
''',
    );

    lintTest(
      'does not lint enum events',
      rule: PreferSealedEvents.new,
      path: 'counter_bloc.dart',
      content: '''
import 'package:bloc/bloc.dart';

enum CounterEvent { increment }

class CounterBloc extends Bloc<CounterEvent, int> {
  CounterBloc() : super(0);
}
''',
    );

    lintTest(
      'does not lint states or cubits',
      rule: PreferSealedEvents.new,
      path: 'counter_cubit.dart',
      content: '''
import 'package:bloc/bloc.dart';

abstract class CounterState {}

class CounterCubit extends Cubit<CounterState> {
  CounterCubit() : super(CounterInitial());
}

class CounterInitial extends CounterState {}
''',
    );

    lintTest(
      'handles generics on the bloc and nested type arguments',
      rule: PreferSealedEvents.new,
      path: 'counter_bloc.dart',
      content: '''
import 'package:bloc/bloc.dart';

class CounterEvent {}
      ^^^^^^^^^^^^

class CounterBloc<T> extends Bloc<CounterEvent, Map<String, List<T>>> {
  CounterBloc() : super({});
}
''',
    );
  });
}
