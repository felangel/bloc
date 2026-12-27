import 'package:bloc_concurrency_visualizer/timeline/timeline.dart';
import 'package:material_ui/material_ui.dart';

void main() => runApp(const MyApp());

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Bloc Concurrency Visualizer',
      theme: .from(colorScheme: .fromSeed(seedColor: Colors.teal)),
      home: const TimelinePage(),
    );
  }
}
