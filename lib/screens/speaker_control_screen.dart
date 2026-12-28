import 'package:material_ui/material_ui.dart';
import '../models/speaker.dart';

class SpeakerControlScreen extends StatefulWidget {
  final Speaker speaker;

  const SpeakerControlScreen({
    super.key,
    required this.speaker,
  });

  @override
  State<SpeakerControlScreen> createState() => _SpeakerControlScreenState();
}

class _SpeakerControlScreenState extends State<SpeakerControlScreen> {
  @override
  Widget build(BuildContext context) {
    final speaker = widget.speaker;

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        elevation: 0,
        title: Row(
          children: [
            const Icon(Icons.graphic_eq, color: Colors.white, size: 22),
            const SizedBox(width: 10),
            Text(
              '${speaker.name.toUpperCase()} CONTROL',
              style: const TextStyle(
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
                speaker.connected ? 'ONLINE' : 'STANDBY',
                style: TextStyle(
                  fontSize: 12,
                  letterSpacing: 1,
                  color: speaker.connected ? Colors.white : Colors.amber,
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
            borderRadius: BorderRadius.circular(14),
          ),
          child: Column(
            children: [
              // Top telemetry Strip
              Row(
                children: [
                  Expanded(
                    child: _buildTelemetryCard(
                      icon: Icons.battery_charging_full,
                      label: 'BATTERY LEVEL',
                      value: '${speaker.batteryLevel}%',
                      warning: speaker.batteryLevel < 25,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: _buildTelemetryCard(
                      icon: Icons.wifi,
                      label: 'SIGNAL STRENGTH',
                      value: '${speaker.signalStrength}%',
                      warning: speaker.signalStrength < 40,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 24),

              // Center B&O Vertical Level Fader
              Expanded(
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 20),
                  decoration: BoxDecoration(
                    color: Colors.grey[900]!.withValues(alpha: 0.35),
                    border: Border.all(color: Colors.grey[800]!),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        'OUTPUT GAIN',
                        style: TextStyle(
                          color: Colors.grey[400],
                          fontSize: 12,
                          letterSpacing: 1.4,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 16),
                      Expanded(
                        child: RotatedBox(
                          quarterTurns: 3,
                          child: SliderTheme(
                            data: SliderTheme.of(context).copyWith(
                              activeTrackColor: speaker.muted
                                  ? Colors.grey[600]
                                  : Colors.white,
                              inactiveTrackColor: Colors.grey[850],
                              thumbColor: speaker.muted
                                  ? Colors.grey[500]
                                  : Colors.white,
                              trackHeight: 5,
                              thumbShape: const RoundSliderThumbShape(
                                enabledThumbRadius: 9,
                              ),
                            ),
                            child: Slider(
                              min: 0,
                              max: 100,
                              value: speaker.volume.toDouble().clamp(0, 100),
                              onChanged: (value) {
                                setState(() {
                                  speaker.volume = value.toInt();
                                });
                              },
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        speaker.muted ? 'MUTED' : '${speaker.volume}%',
                        style: TextStyle(
                          color: speaker.muted ? Colors.amber : Colors.white,
                          fontSize: 22,
                          letterSpacing: 1.2,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 20),

              // Bottom Mute Toggle Button
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    foregroundColor:
                        speaker.muted ? Colors.black : Colors.white,
                    backgroundColor:
                        speaker.muted ? Colors.white : Colors.black,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    side: const BorderSide(color: Colors.white, width: 1.5),
                    shape: RoundedRectangleBorder(),
                  ),
                  onPressed: () {
                    setState(() {
                      speaker.muted = !speaker.muted;
                    });
                  },
                  icon: Icon(
                    speaker.muted ? Icons.volume_up : Icons.volume_off,
                    size: 18,
                  ),
                  label: Text(
                    speaker.muted ? 'UNMUTE SPEAKER' : ' MUTE SPEAKER',
                    style: const TextStyle(
                      fontSize: 13,
                      letterSpacing: 1,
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

  Widget _buildTelemetryCard({
    required IconData icon,
    required String label,
    required String value,
    required bool warning,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.grey[900]!.withValues(alpha: 0.35),
        border: Border.all(
          color: warning ? Colors.amber : Colors.white,
          width: 1.5,
        ),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(
            icon,
            color: warning ? Colors.amber : Colors.white,
            size: 24,
          ),
          const SizedBox(width: 14),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: TextStyle(
                  color: Colors.grey[400],
                  fontSize: 10,
                  letterSpacing: 1.1,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                value,
                style: TextStyle(
                  color: warning ? Colors.amber : Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
