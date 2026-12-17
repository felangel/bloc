import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';

final theme = ThemeData(
  textTheme: GoogleFonts.openSansTextTheme(),
  appBarTheme: const AppBarTheme(
    backgroundColor: .fromARGB(255, 113, 243, 230),
    elevation: 4,
  ),
  colorScheme: const .light(
    primary: Color(0xFF0097A7),
    secondary: Color(0xFF009688),
    surface: Color(0xFFE0F2F1),
  ),
  inputDecorationTheme: InputDecorationTheme(
    border: OutlineInputBorder(borderRadius: .circular(8)),
  ),
);
