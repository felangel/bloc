import 'package:bloc_lint/src/rules/rules.dart';
import 'package:test/test.dart';

import '../lint_test_helper.dart';

void main() {
  group(PreferContextSelect, () {
    group('lints when', () {
      lintTest(
        'a property of the watched state is read directly',
        rule: PreferContextSelect.new,
        path: 'my_widget.dart',
        content: '''
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class MyWidget extends StatelessWidget {
  const MyWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final count = context.watch<CounterBloc>().state.count;
                  ^^^^^^^^^^^^^
    return Text('\$count');
  }
}
''',
      );

      lintTest(
        'a property of the watched state is read in an interpolation',
        rule: PreferContextSelect.new,
        path: 'my_widget.dart',
        content: '''
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class MyWidget extends StatelessWidget {
  const MyWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Text('\${context.watch<CounterCubit>().state.count}');
                   ^^^^^^^^^^^^^
  }
}
''',
      );

      lintTest(
        'a nullable property of the watched state is read',
        rule: PreferContextSelect.new,
        path: 'my_widget.dart',
        content: '''
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class MyWidget extends StatelessWidget {
  const MyWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final name = context.watch<UserCubit>().state?.name;
                 ^^^^^^^^^^^^^
    return Text(name ?? '');
  }
}
''',
      );

      lintTest(
        'a local variable of the watched state only reads properties',
        rule: PreferContextSelect.new,
        path: 'my_widget.dart',
        content: '''
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class MyWidget extends StatelessWidget {
  const MyWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<CounterBloc>().state;
                  ^^^^^^^^^^^^^
    if (state.isLoading) return const SizedBox();
    return Text('\${state.count}');
  }
}
''',
      );

      lintTest(
        'a local variable of the watched state reads properties in closures',
        rule: PreferContextSelect.new,
        path: 'my_widget.dart',
        content: '''
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class MyWidget extends StatelessWidget {
  const MyWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<CounterBloc>().state;
                  ^^^^^^^^^^^^^
    return GestureDetector(
      onTap: () => print(state.count),
      child: Builder(
        builder: (context) {
          return Text('\${state.count}');
        },
      ),
    );
  }
}
''',
      );

      lintTest(
        'a local variable of the watched state reads a property in a named '
        'argument with the same name',
        rule: PreferContextSelect.new,
        path: 'my_widget.dart',
        content: '''
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class MyWidget extends StatelessWidget {
  const MyWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<CounterBloc>().state;
                  ^^^^^^^^^^^^^
    return Header(state: state.count);
  }
}
''',
      );
    });

    group('does not lint when', () {
      lintTest(
        'a local variable of the watched state reads a property and is '
        'later passed as a whole',
        rule: PreferContextSelect.new,
        path: 'my_widget.dart',
        content: '''
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class MyWidget extends StatelessWidget {
  const MyWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<CounterBloc>().state;
    return Column(
      children: [
        Text('\${state.count}'),
        Details(state: state),
      ],
    );
  }
}
''',
      );

      lintTest(
        'a local variable of the watched state is passed as a whole inside '
        'a closure',
        rule: PreferContextSelect.new,
        path: 'my_widget.dart',
        content: '''
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class MyWidget extends StatelessWidget {
  const MyWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<CounterBloc>().state;
    return Builder(
      builder: (context) {
        if (state.isLoading) return const SizedBox();
        return Details(state: state);
      },
    );
  }
}
''',
      );

      lintTest(
        'the whole watched state is used',
        rule: PreferContextSelect.new,
        path: 'my_widget.dart',
        content: '''
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class MyWidget extends StatelessWidget {
  const MyWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<CounterBloc>().state;
    return CounterView(state: state);
  }
}
''',
      );

      lintTest(
        'a local variable of the watched state is used as a whole once',
        rule: PreferContextSelect.new,
        path: 'my_widget.dart',
        content: '''
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class MyWidget extends StatelessWidget {
  const MyWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<CounterBloc>().state;
    if (state is CounterLoading) return const SizedBox();
    return Text('\${state.count}');
  }
}
''',
      );

      lintTest(
        'a method is called on the watched state',
        rule: PreferContextSelect.new,
        path: 'my_widget.dart',
        content: '''
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class MyWidget extends StatelessWidget {
  const MyWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final copy = context.watch<CounterBloc>().state.copyWith(count: 0);
    return CounterView(state: copy);
  }
}
''',
      );

      lintTest(
        'the watched state is used directly',
        rule: PreferContextSelect.new,
        path: 'my_widget.dart',
        content: '''
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class MyWidget extends StatelessWidget {
  const MyWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Text('\${context.watch<CounterCubit>().state}');
  }
}
''',
      );

      lintTest(
        'context.select is used',
        rule: PreferContextSelect.new,
        path: 'my_widget.dart',
        content: '''
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class MyWidget extends StatelessWidget {
  const MyWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final count = context.select<CounterBloc, int>(
      (bloc) => bloc.state.count,
    );
    return Text('\$count');
  }
}
''',
      );

      lintTest(
        'context.read is used',
        rule: PreferContextSelect.new,
        path: 'my_widget.dart',
        content: '''
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class MyWidget extends StatelessWidget {
  const MyWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final count = context.read<CounterBloc>().state.count;
    return Text('\$count');
  }
}
''',
      );

      lintTest(
        'the watched type is not a bloc',
        rule: PreferContextSelect.new,
        path: 'my_widget.dart',
        content: '''
import 'package:flutter/widgets.dart';
import 'package:provider/provider.dart';

class MyWidget extends StatelessWidget {
  const MyWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final count = context.watch<CounterNotifier>().state.count;
    return Text('\$count');
  }
}
''',
      );
    });
  });
}
