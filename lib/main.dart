import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'services/theme_service.dart';
import 'screens/home_screen.dart';
import 'screens/theme_picker_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final prefs = await SharedPreferences.getInstance();
  final hasChosenTheme = prefs.getBool('has_chosen_theme') ?? false;

  runApp(MyApp(showThemeOnboarding: !hasChosenTheme));
}

class MyApp extends StatelessWidget {
  final bool showThemeOnboarding;

  const MyApp({super.key, required this.showThemeOnboarding});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: ThemeService(),
      builder: (context, _) {
        final theme = ThemeService().current;
        return MaterialApp(
          title: 'Bluetooth Party Hub',
          debugShowCheckedModeBanner: false,
          theme: ThemeData.dark().copyWith(
            scaffoldBackgroundColor: theme.background,
          ),
          home: showThemeOnboarding
              ? const ThemePickerScreen(isFirstLaunch: true)
              : const HomeScreen(),
        );
      },
    );
  }
}

