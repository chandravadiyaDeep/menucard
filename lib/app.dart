import 'package:material_ui/material_ui.dart';

import 'screens/scanner_home_page.dart';

class ScanWiseApp extends StatelessWidget {
  const ScanWiseApp({super.key});

  static const Color ink = Color(0xFF080D18);
  static const Color panel = Color(0xFF111A2B);
  static const Color cyan = Color(0xFF54E4E2);
  static const Color muted = Color(0xFF9AA8BC);

  @override
  Widget build(BuildContext context) {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: cyan,
      brightness: Brightness.dark,
      surface: panel,
    );

    return MaterialApp(
      title: 'ScanWise',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        colorScheme: colorScheme,
        scaffoldBackgroundColor: ink,
        fontFamily: 'Roboto',
        appBarTheme: const AppBarTheme(
          backgroundColor: ink,
          foregroundColor: Colors.white,
          centerTitle: false,
          elevation: 0,
        ),
        cardTheme: CardThemeData(
          color: panel,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
            side: BorderSide(color: Colors.white.withValues(alpha: 0.07)),
          ),
        ),
        snackBarTheme: SnackBarThemeData(
          behavior: SnackBarBehavior.floating,
          backgroundColor: const Color(0xFF1C2940),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
        textTheme: const TextTheme(
          headlineMedium: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w800,
            letterSpacing: -1.1,
          ),
          titleLarge: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w700,
          ),
          bodyMedium: TextStyle(color: Color(0xFFD7DFEA), height: 1.45),
          bodySmall: TextStyle(color: muted, height: 1.4),
        ),
      ),
      home: const ScannerHomePage(),
    );
  }
}
