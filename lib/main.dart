import 'package:material_ui/material_ui.dart';
import 'screens/analyzer_screen.dart';
import 'theme/alpine_theme.dart';

void main() {
  runApp(const VintageBandsApp());
}

class VintageBandsApp extends StatelessWidget {
  const VintageBandsApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'VintageBands',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: AlpineTheme.background,
        colorScheme: const ColorScheme.dark(
          primary: AlpineTheme.blue,
          secondary: AlpineTheme.green,
          surface: AlpineTheme.panel,
        ),
        useMaterial3: true,
      ),
      home: const AnalyzerScreen(),
    );
  }
}
