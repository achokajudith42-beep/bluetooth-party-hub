import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AppConsoleTheme {
  final String id;
  final String name;
  final String subtitle;
  final Brightness brightness;
  final Color background;
  final Color surface;
  final Color foreground;
  final Color border;
  final Color mutedText;
  final Color warning;

  const AppConsoleTheme({
    required this.id,
    required this.name,
    required this.subtitle,
    required this.brightness,
    required this.background,
    required this.surface,
    required this.foreground,
    required this.border,
    required this.mutedText,
    required this.warning,
  });
}

class ThemeService extends ChangeNotifier {

  static final ThemeService _instance = ThemeService._internal();
  factory ThemeService() => _instance;
  ThemeService._internal();

  static const String _themeKey = 'selected_console_theme';
  static const String _firstLaunchKey = 'has_completed_theme_onboarding';

  static const List<AppConsoleTheme> themes = [
    AppConsoleTheme(
      id: 'bo_black',
     name: 'B&O Pitch Black',
     subtitle: 'High-contrast pure black audio console (Default)',
     brightness: Brightness.dark,
     background: Color(0xFF000000),
     surface: Color(0xFF141414),
    foreground: Color(0xFFFFFFFF),
     border: Color(0xFFFFFFFF),
     mutedText: Color(0xFF9E9E9E),
     warning: Color(0xFFFFB300),
    ),
    AppConsoleTheme(
      id: 'bo_nordic_light',
     name: 'B&O Nordic Light',
     subtitle: 'Warm architectural stone with crisp charcaol lines',
     brightness: Brightness.light,
     background: Color(0xFFF7F6F2),
     surface: Color(0xFFECEAE2),
     foreground: Color(0xFF191817),
     border: Color(0xFF191817),
     mutedText: Color(0xFF63605B),
     warning: Color(0xFFD97706),
    ),
    AppConsoleTheme(
      id: 'midnight_slate',
     name: 'Midnight Slate',
     subtitle: 'VS Code Dark+ inspired deep navy with ice-blue accents',
     brightness: Brightness.dark,
    background: Color(0xFF0F141F),
     surface: Color(0xFF192233),
     foreground: Color(0xFFF1F5F9),
     border: Color(0xFF7DD3FC),
     mutedText: Color(0xFF94A3B8),
     warning: Color(0xFFFBBF24),
    ),
    AppConsoleTheme(
      id: 'amber_studio',
     name: 'Amber Studio HC',
     subtitle: 'Pure black mastering console with warm gold indicators',
     brightness: Brightness.dark,
     background: Color(0xFF000000),
     surface: Color(0xFF161208),
     foreground: Color(0xFFFFD54F),
     border: Color(0xFFFFB300),
     mutedText: Color(0xFFBca05A),
     warning: Color(0xFFFF5252),
    ),
  ];

  AppConsoleTheme  _currentTheme = themes[0];
  bool _hasCompletedOnboarding = true;

  AppConsoleTheme get current => _currentTheme;
  bool get hasCompletedOnboarding => _hasCompletedOnboarding;

  Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    final savedId = prefs.getString(_themeKey) ?? 'bo_black';
    _hasCompletedOnboarding = prefs.getBool(_firstLaunchKey) ?? false;
    _currentTheme = themes.firstWhere(
    (t) => t.id == savedId,
    orElse: () => themes[0],
    );
    notifyListeners();
  }

  Future<void> setTheme(String themeId) async {
    _currentTheme = themes.firstWhere(
      (t) => t.id == themeId,
      orElse: () => themes[0],
    );
    notifyListeners();

    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_firstLaunchKey, true); 
  }

  ThemeData buildMaterialTheme() {
    final t = _currentTheme;
    return ThemeData(
      brightness: t.brightness,
      scaffoldBackgroundColor: t.background,
      primaryColor: t.foreground,
      colorScheme: ColorScheme(
        brightness: t.brightness,
       primary: t.foreground,
       onPrimary: t.background, 
      secondary: t.border,
       onSecondary: t.background,
       error: t.warning,
       onError: t.background,
       surface: t.surface,
       onSurface: t.background,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: t.background,
        foregroundColor: t.foreground,
        elevation: 0,
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: t.surface,
        contentTextStyle: TextStyle(color: t.foreground),
      ),
    );
  }
}