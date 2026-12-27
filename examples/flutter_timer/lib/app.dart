import 'package:flutter_timer/timer/timer.dart';
import 'package:material_ui/material_ui.dart';

class App extends StatelessWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flutter Timer',
      theme: ThemeData(
        colorScheme: const .light(primary: .fromRGBO(72, 74, 126, 1)),
      ),
      home: const TimerPage(),
    );
  }
}
