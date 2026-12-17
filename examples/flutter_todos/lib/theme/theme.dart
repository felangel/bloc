import 'package:material_ui/material_ui.dart';

class FlutterTodosTheme {
  static ThemeData get light => ThemeData(
    appBarTheme: const AppBarTheme(
      backgroundColor: .fromARGB(255, 117, 208, 247),
    ),
    colorScheme: .fromSeed(seedColor: const Color(0xFF13B9FF)),
    snackBarTheme: const SnackBarThemeData(behavior: .floating),
  );

  static ThemeData get dark => ThemeData(
    appBarTheme: const AppBarTheme(
      backgroundColor: .fromARGB(255, 16, 46, 59),
    ),
    colorScheme: .fromSeed(
      brightness: .dark,
      seedColor: const Color(0xFF13B9FF),
    ),
    snackBarTheme: const SnackBarThemeData(behavior: .floating),
  );
}
