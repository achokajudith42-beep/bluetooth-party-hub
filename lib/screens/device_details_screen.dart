import 'package:material_ui/material_ui.dart';
import '../services/timeline_service.dart';

class DeviceDetailsScreen extends StatefulWidget {
  final String deviceName;
  final String deviceId;
  final TimelineService timelineService = TimelineService();

  DeviceDetailsScreen({
    super.key,
    required this.deviceName,
    required this.deviceId,
  });

  @override
  State<DeviceDetailsScreen> createState() => _DeviceDetailsScreenState();
}

class _DeviceDetailsScreenState extends State<DeviceDetailsScreen> {
  bool connected = false;

  bool addedToGroup = false;

  String currentGroup = 'No Group';

  int batteryLevel = 100;

  int signalStrength = 100;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        elevation: 0,
        title: const Row(
          children: [
            Icon(Icons.graphic_eq, color: Colors.white, size: 22),
            SizedBox(width: 10),
            Text(
              'DEVICE CONSOLE',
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
                connected ? 'LINK ACTIVE' : 'DISCONNECTED',
                style: TextStyle(
                  fontSize: 12,
                  letterSpacing: 1,
                  color: connected ? Colors.white : Colors.amber,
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
              // Device Header Banner
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.grey[900]!.withValues(alpha: 0.35),
                  border: Border.all(color: Colors.grey[800]!),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.speaker, color: Colors.white, size: 32),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            widget.deviceName.toUpperCase(),
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 18,
                              letterSpacing: 1.2,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'DEVICE ID: ${widget.deviceId}',
                            style: TextStyle(
                              color: Colors.grey[500],
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              // Telemetry Badges Row
              Row(
                children: [
                  Expanded(
                    child: _buildDetailTile(
                      label: 'CONNECTION',
                      value: connected ? 'CONNECTED' : 'DISCONNECTED',
                      highlight: connected,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: _buildDetailTile(
                      label: 'GROUP ASSIGNMENT',
                      value: currentGroup.toUpperCase(),
                      highlight: addedToGroup,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: _buildDetailTile(
                      label: 'BATTERY / SIGNAL ',
                      value: '$batteryLevel% . $signalStrength%',
                      highlight: true,
                    ),
                  ),
                ],
              ),

              const Spacer(),

              //Bottom Console Actions
              Row(
                children: [
                  Expanded(
                    child: _buildConsoleButton(
                      label: connected ? 'DISCONNECT DEVICE' : 'CONNECT DEVICE',
                      filled: connected,
                      onPressed: () {
                        setState(() {
                          connected = !connected;
                          widget.timelineService.addLog(
                            connected
                                ? '${widget.deviceName} Connected'
                                : '${widget.deviceName} Disconnected',
                          );
                        });
                      },
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: _buildConsoleButton(
                      label: addedToGroup
                          ? 'ASSIGNED TO PARTY GROUP'
                          : 'ADD TO PARTY GROUP',
                      filled: addedToGroup,
                      onPressed: () async {
                        setState(() {
                          addedToGroup = true;
                          currentGroup = 'Party Group';
                        });

                        await widget.timelineService.addLog(
                          '${widget.deviceName} Added To Party Group',
                        );

                        if (!context.mounted) return;
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              '${widget.deviceName} added to Party Group',
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDetailTile({
    required String label,
    required String value,
    required bool highlight,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.grey[900]!.withValues(alpha: 0.35),
        border: Border.all(
          color: highlight ? Colors.white : Colors.grey[700]!,
          width: 1.5,
        ),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              color: Colors.grey[400],
              fontSize: 10,
              letterSpacing: 1.2,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(
              color: highlight ? Colors.white : Colors.amber,
              fontSize: 15,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildConsoleButton({
    required String label,
    required bool filled,
    required VoidCallback onPressed,
  }) {
    return OutlinedButton(
      style: OutlinedButton.styleFrom(
        foregroundColor: filled ? Colors.black : Colors.white,
        backgroundColor: filled ? Colors.white : Colors.black,
        padding: const EdgeInsets.symmetric(vertical: 16),
        side: const BorderSide(color: Colors.white, width: 1.5),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
        ),
      ),
      onPressed: onPressed,
      child: Text(
        label,
        style: const TextStyle(
          fontSize: 13,
          letterSpacing: 1,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
