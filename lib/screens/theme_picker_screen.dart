
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/theme_service.dart';
import '../widgets/tv_focusable.dart';
import 'home_screen.dart';

class ThemePickerScreen extends StatefulWidget {
final bool isFirstLaunch;

const ThemePickerScreen({
super.key,
this.isFirstLaunch = false,
});

@override
State<ThemePickerScreen> createState() => _ThemePickerScreenState();
}

class _ThemePickerScreenState extends State<ThemePickerScreen> {
  final ThemeService _themeService = ThemeService();

  Future<void> _finishAndContinue() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('has_chosen_theme', true);
    if (!mounted) return;

    if (widget.isFirstLaunch) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const HomeScreen()),
      );
    } else {
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _themeService,
      builder: (context, _) {
        final active = _themeService.current;

        return Scaffold(
          backgroundColor: active.background,
          appBar: AppBar(
            backgroundColor: active.background,
            foregroundColor: active.foreground,
            automaticallyImplyLeading: !widget.isFirstLaunch,
            title: const Row(
              children: [
                Icon(Icons.palette_outlined, size: 22),
                SizedBox(width: 10),
                Text(
                  'CHOOSE YOUR LOOK',
                  style: TextStyle(
                    letterSpacing: 1.8,
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
            actions: [
              if (widget.isFirstLaunch)
                TextButton(
                  onPressed: _finishAndContinue,
                  child: Text(
                    'SKIP',
                    style: TextStyle(
                      color: active.mutedText,
                      letterSpacing: 1.2,
                    ),
                  ),
                ),
            ],
          ),
          body: Padding(
            padding: const EdgeInsets.all(20),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: active.background,
                border: Border.all(color: active.border, width: 1.5),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.isFirstLaunch
                        ? 'WELCOME TO BLUETOOTH PARTY HUB'
                        : 'CONSOLE COLOR THEME',
                    style: TextStyle(
                      color: active.foreground,
                      fontSize: 14,
                      letterSpacing: 1.4,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Select a display theme tailored for your room lighting or TV screen. You can change this anytime in Settings.',
                    style: TextStyle(
                      color: active.mutedText,
                      fontSize: 13,
                    ),
                  ),
                  const SizedBox(height: 22),

                  // 2*2 Theme Preview Grid
                  Expanded(
                    child: LayoutBuilder(
                      builder: (context, constraints) {
                        final isWide = constraints.maxWidth > 650;
                        return GridView.count(
                          crossAxisCount: isWide ? 2 : 1,
                          mainAxisSpacing: 16,
                          crossAxisSpacing: 16,
                          childAspectRatio: isWide ? 2.6 : 3.4,
                          children: ThemeService.themes.map((option) {
                            final isSelected = option.id == active.id;
                            return TvFocusable(
                              autofocus: isSelected,
                              onTap: () => _themeService.setTheme(option.id),
                              child: Container(
                                padding: const EdgeInsets.all(18),
                                decoration: BoxDecoration(
                                  color: option.background,
                                  border: Border.all(
                                    color: option.border,
                                    width: isSelected ? 2.5 : 1.2,
                                  ),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Row(
                                  children: [
                                    // Mini Console Windows Swatch Preview
                                    Container(
                                      width: 68,
                                      height: 48,
                                      padding: const EdgeInsets.all(6),
                                      decoration: BoxDecoration(
                                        color: option.surface,
                                        border: Border.all(
                                          color: option.border,
                                          width: 1.2,
                                        ),
                                        borderRadius: BorderRadius.circular(6),
                                      ),
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        children: [
                                          Container(
                                            height: 6,
                                            width: 34,
                                            color: option.foreground,
                                          ),
                                          Row(
                                            children: [
                                              Container(
                                                height: 14,
                                                width: 6,
                                                color: option.border,
                                              ),
                                              const SizedBox(width: 4),
                                              Container(
                                                height: 10,
                                                width: 6,
                                                color: option.warning,
                                              ),
                                            ],
                                          ),
                                        ],
                                      ),
                                    ),
                                    const SizedBox(width: 16),
                                    Expanded(
                                      child: Column(
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            option.name.toUpperCase(),
                                            style: TextStyle(
                                              color: option.foreground,
                                              fontSize: 15,
                                              letterSpacing: 1.1,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                          const SizedBox(height: 4),
                                          Text(
                                            option.subtitle,
                                            maxLines: 2,
                                            overflow: TextOverflow.ellipsis,
                                            style: TextStyle(
                                              color: option.mutedText,
                                              fontSize: 12,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    Icon(
                                      isSelected
                                          ? Icons.check_circle
                                          : Icons.radio_button_unchecked,
                                      color: option.border,
                                      size: 22,
                                    ),
                                  ],
                                ),
                              ),
                            );
                          }).toList(),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Bottom Confirm Button
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: active.background,
                        backgroundColor: active.foreground,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        side: BorderSide(color: active.border, width: 1.5),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      onPressed: _finishAndContinue,
                      icon: const Icon(Icons.check, size: 18),
                      label: Text(
                        widget.isFirstLaunch
                            ? 'CONTINUE WITH ${active.name.toUpperCase()}'
                            : 'APPLY ${active.name.toUpperCase()}',
                        style: const TextStyle(
                          fontSize: 13,
                          letterSpacing: 1.1,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
