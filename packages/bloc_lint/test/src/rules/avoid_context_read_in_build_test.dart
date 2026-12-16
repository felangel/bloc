import 'package:bloc_lint/src/rules/rules.dart';
import 'package:test/test.dart';

import '../lint_test_helper.dart';

void main() {
  group(AvoidContextReadInBuild, () {
    group('lints when', () {
      lintTest(
        'context.read is assigned in build',
        rule: AvoidContextReadInBuild.new,
        path: 'my_widget.dart',
        content: r'''
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class MyWidget extends StatelessWidget {
  const MyWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<CounterBloc>();
                 ^^^^^^^^^^^^
    return TextButton(
      onPressed: () => bloc.add(const CounterIncremented()),
      child: Text('${bloc.state}'),
    );
  }
}
''',
      );

      lintTest(
        'context.read is used directly in the widget tree',
        rule: AvoidContextReadInBuild.new,
        path: 'my_widget.dart',
        content: r'''
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class MyWidget extends StatelessWidget {
  const MyWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Text('${context.read<CounterBloc>().state}');
                   ^^^^^^^^^^^^
  }
}
''',
      );

      lintTest(
        'context.read is in the build of a State',
        rule: AvoidContextReadInBuild.new,
        path: 'my_widget.dart',
        content: '''
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class MyWidget extends StatefulWidget {
  const MyWidget({super.key});

  @override
  State<MyWidget> createState() => _MyWidgetState();
}

class _MyWidgetState extends State<MyWidget> {
  @override
  Widget build(BuildContext context) {
    context.read<CounterBloc>();
    ^^^^^^^^^^^^
    return const SizedBox();
  }
}
''',
      );

      lintTest(
        'context.read follows a closure in build',
        rule: AvoidContextReadInBuild.new,
        path: 'my_widget.dart',
        content: '''
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class MyWidget extends StatelessWidget {
  const MyWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final a = () => context.read<CounterBloc>();
    context.read<CounterBloc>();
    ^^^^^^^^^^^^
    return const SizedBox();
  }
}
''',
      );
    });

    group('does not lint when', () {
      lintTest(
        'context.read is in a callback',
        rule: AvoidContextReadInBuild.new,
        path: 'my_widget.dart',
        content: '''
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class MyWidget extends StatelessWidget {
  const MyWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return TextButton(
      onPressed: () => context.read<CounterBloc>().add(const CounterIncremented()),
      child: const Text('+'),
    );
  }
}
''',
      );

      lintTest(
        'context.read is in a block callback',
        rule: AvoidContextReadInBuild.new,
        path: 'my_widget.dart',
        content: '''
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class MyWidget extends StatelessWidget {
  const MyWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return TextButton(
      onPressed: () {
        context.read<CounterBloc>().add(const CounterIncremented());
      },
      child: const Text('+'),
    );
  }
}
''',
      );

      lintTest(
        'context.read is in a local function',
        rule: AvoidContextReadInBuild.new,
        path: 'my_widget.dart',
        content: '''
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class MyWidget extends StatelessWidget {
  const MyWidget({super.key});

  @override
  Widget build(BuildContext context) {
    void increment() => context.read<CounterBloc>().add(const CounterIncremented());
    return TextButton(onPressed: increment, child: const Text('+'));
  }
}
''',
      );

      lintTest(
        'context.read is in a provider create',
        rule: AvoidContextReadInBuild.new,
        path: 'my_widget.dart',
        content: '''
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class MyWidget extends StatelessWidget {
  const MyWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => CounterBloc(context.read<Repository>()),
      child: const SizedBox(),
    );
  }
}
''',
      );

      lintTest(
        'context.watch or context.select are used',
        rule: AvoidContextReadInBuild.new,
        path: 'my_widget.dart',
        content: '''
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class MyWidget extends StatelessWidget {
  const MyWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final a = context.watch<CounterBloc>().state;
    final b = context.select<CounterBloc, int>((bloc) => bloc.state);
    return const SizedBox();
  }
}
''',
      );

      lintTest(
        'context.read is outside of build',
        rule: AvoidContextReadInBuild.new,
        path: 'my_widget.dart',
        content: '''
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class MyWidget extends StatefulWidget {
  const MyWidget({super.key});

  @override
  State<MyWidget> createState() => _MyWidgetState();
}

class _MyWidgetState extends State<MyWidget> {
  late final CounterBloc bloc;

  @override
  void initState() {
    super.initState();
    bloc = context.read<CounterBloc>();
  }

  void increment() => context.read<CounterBloc>().add(const CounterIncremented());

  @override
  Widget build(BuildContext context) {
    return const SizedBox();
  }
}
''',
      );

      lintTest(
        'read is not on context',
        rule: AvoidContextReadInBuild.new,
        path: 'my_widget.dart',
        content: '''
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class MyWidget extends StatelessWidget {
  const MyWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final value = repository.read<int>();
    return const SizedBox();
  }
}
''',
      );
    });
  });
}
