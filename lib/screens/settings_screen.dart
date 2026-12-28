import 'package:bluetooth_party_hub/screens/theme_picker_screen.dart' as theme_picker;
import 'package:bluetooth_party_hub/services/theme_service.dart';
import 'package:material_ui/material_ui.dart';

import '../services/storage_service.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({
    super.key,
  });

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final StorageService storageService = StorageService();

  bool autoRecoveryEnabled = true;

  double defaultVolume = 80;

  bool analyticsEnabled = true;

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    final autoRecovery = await storageService.loadAutoRecovery();

    final volume = await storageService.loadDefaultVolume();

    final analytics = await storageService.loadAnalyticsEnabled();

    if (!mounted) return;
    setState(() {
      autoRecoveryEnabled = autoRecovery;

      defaultVolume = volume;

      analyticsEnabled = analytics;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        elevation: 0,
        title:  Row(
          children: [
            Icon(Icons.graphic_eq, color: Colors.white, size: 22),
           const SizedBox(width: 10),
             const Text(
              'SYSTEM SETTINGS',
              style: TextStyle(
                letterSpacing: 1.8,
                fontSize: 16,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
        actions: [
          Center(
            child: Padding(
              padding: const EdgeInsets.only(right: 20),
              child: Text(
                'AUDIO HUB PREFERENCES',
                style: TextStyle(
                  fontSize: 12,
                  letterSpacing: 1,
                  color: Colors.grey[400],
                ),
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
            color: Colors.black,
            border: Border.all(color: Colors.white, width: 1.5),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'CONSOLE CONFIGURATION',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 13,
                  letterSpacing: 1.4,
                  fontWeight: FontWeight.w600,
                ),
              ),

              const SizedBox(
                height: 18,
              ),

              // Auto Recovery Toggle Card
              _buildToggleCard(
                title: 'AUTO RECOVERY',
                subtitle: 'Automatically reconnect offline speakers',
                value: autoRecoveryEnabled,
                onChanged: (value) {
                  setState(() {
                    autoRecoveryEnabled = value;
                  });
                },
              ),

              const SizedBox(
                height: 14,
              ),

              //Analytics Toggle Card
              _buildToggleCard(
                title: 'ANALYTICS TRACKING',
                subtitle: 'Record speaker usage and activity logs',
                value: analyticsEnabled,
                onChanged: (value) {
                  setState(() {
                    analyticsEnabled = value;
                  });
                },
              ),

              const SizedBox(height: 14),

              // Default Volume Slider Card
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: Colors.grey[900]!.withValues(alpha: 0.35),
                  border: Border.all(color: Colors.white, width: 1.5),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'DEFAULT STARTUP VOLUME',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 14,
                            letterSpacing: 1,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        Text(
                          '${defaultVolume.toInt()}',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                    Text(
                      '${defaultVolume.toInt()}%',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 10),
                    SliderTheme(
                      data: SliderTheme.of(context).copyWith(
                        activeTrackColor: Colors.white,
                        inactiveTrackColor: Colors.grey[850],
                        thumbColor: Colors.white,
                        trackHeight: 4,
                        thumbShape: const RoundSliderThumbShape(
                          enabledThumbRadius: 8,
                        ),
                      ),
                      child: Slider(
                        value: defaultVolume.clamp(0, 100),
                        min: 0,
                        max: 100,
                        onChanged: (value) {
                          setState(() {
                            defaultVolume = value;
                          });
                        },
                      ),
                    ),
                  ],
                ),
              ),

              // Add inside SettingsScreen's Column right above const Space(),:
              const SizedBox(height: 14),

              // Console Color Theme Picker Card
              InkWell(
                onTap: () async { 
                  await Navigator.push( 
                  context,
                  MaterialPageRoute(
                    builder: (_) =>
                         const theme_picker.ThemePickerScreen(isFirstLaunch: false) as Widget,
                  ),
                );
                if (mounted) setState(() {});
  },
  borderRadius: BorderRadius.circular(12),
  child: Container(
    padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
    decoration: BoxDecoration(
      color: ThemeService().current.surface,
      border: Border.all(color: ThemeService().current.border, width: 1.5),
      borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(
            Icons.palette_outlined,
             color: ThemeService().current.foreground,
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'CONSOLE COLOR THEME',
                  style:TextStyle(
                  color: ThemeService().current.foreground,
                  fontSize: 14,
                  letterSpacing: 1,
                  fontWeight: FontWeight.w600,
                ),
            ),
            const SizedBox(height: 4),
            Text(
              'ACTIVE: ${ThemeService().current.name}',
              style: TextStyle(
                color: ThemeService().current.mutedText,
                fontSize: 12,
              ),
            ),
        ],
      ),
      ),
      Icon(
        Icons.arrow_forward_ios,
        color: ThemeService().current.foreground,
        size: 16,
      ),
      ],
    ),
  ),
  ),
                  
                

              const Spacer(),

              //Save Settings Button
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.black,
                    backgroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    side: const BorderSide(color: Colors.white, width: 1.5),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  onPressed: () async {
                    final scaffoldMessenger = ScaffoldMessenger.of(context);

                    await storageService.saveAutoRecovery(autoRecoveryEnabled);
                    await storageService.saveDefaultVolume(defaultVolume);
                    await storageService.saveAnalyticsEnabled(analyticsEnabled);

                    if (!mounted) return;
                    scaffoldMessenger.showSnackBar(
                      const SnackBar(
                        content: Text('Settings Saved'),
                      ),
                    );
                  },
                  icon: const Icon(Icons.check, size: 18),
                  label: const Text(
                    'SAVE SETTINGS',
                    style: TextStyle(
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
  }

  Widget _buildToggleCard({
    required String title,
    required String subtitle,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
      decoration: BoxDecoration(
        color: Colors.grey[900]!.withValues(alpha: 0.35),
        border: Border.all(
          color: value ? Colors.white : Colors.grey[700]!,
          width: 1.5,
        ),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 14,
                    letterSpacing: 1,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: TextStyle(
                    color: Colors.grey[400],
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          Switch(
            value: value,
            activeThumbColor: Colors.black,
            activeTrackColor: Colors.white,
            inactiveThumbColor: Colors.grey,
            inactiveTrackColor: Colors.grey[900],
            onChanged: onChanged,
          ),
        ],
      ),
    );
  }
}
