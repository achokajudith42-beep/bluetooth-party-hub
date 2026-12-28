import 'package:material_ui/material_ui.dart';
import 'devices_screen.dart';
import 'groups_screen.dart';
import 'dashboard_screen.dart';
import 'settings_screen.dart';
import '../services/real_bluetooth_service.dart';
import '../widgets/tv_focusable.dart'; // <-- ADDED: Step 2 Improt
import 'discovered_devices_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final RealBluetoothService realBluetoothService = RealBluetoothService();

  bool bluetoothEnabled = false;

  int devicesFound = 0;

  @override
  void initState() {
    super.initState();
    _checkBluetooth();
  }

  Future<void> _checkBluetooth() async {
    final status = await realBluetoothService.isBluetoothOn();

    if (!mounted) return;

    setState(() {
      bluetoothEnabled = status;
    });
  }

  Future<void> _scanDevices() async {
    try {
      final results = await realBluetoothService.getDevices();
      if (!mounted) return;

      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => DiscoveredDevicesScreen(
            devices: results,
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Real Bluetooth scanning requires Android or ios. Running in simulation mode.',
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isTv = MediaQuery.of(context).size.width >= 1200;
    final outerPadding = isTv ? 36.0 : 20.0;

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
              'Bluetooth Party Hub',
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
                'WINDOWS DESKTOP . CONNECTED: $devicesFound',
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
        padding: EdgeInsets.all(outerPadding),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: Colors.black,
            border: Border.all(color: Colors.white, width: 1.5),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Column(
            children: [
              // Top Console Bar: System & Bluetooth Status
              _buildStatusHeader(),

              const SizedBox(height: 24),

              // Center Console: 2*2 Navigation Grid
              Expanded(
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final isWide = constraints.maxWidth > 650;
                    return GridView.count(
                      crossAxisCount: isWide ? 2 : 1,
                      mainAxisSpacing: 16,
                      crossAxisSpacing: 16,
                      childAspectRatio: isWide ? 3.2 : 4.2,
                      children: [
                        _buildConsoleTile(
                          icon: Icons.speaker_group_outlined,
                          title: 'Speaker Groups',
                          subtitle: 'Manager multi-speaker audio & faders',
                          accent: true,
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => GroupsScreen(),
                              ),
                            );
                          },
                        ),
                        _buildConsoleTile(
                          icon: Icons.analytics_outlined,
                          title: 'Dashboard',
                          subtitle: 'Battery health, metrics & event logs',
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => const DashboardScreen(),
                              ),
                            );
                          },
                        ),
                        _buildConsoleTile(
                          icon: Icons.speaker_outlined,
                          title: 'Nearby Speakers',
                          subtitle: 'View paired & active audio endpoints',
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => const DevicesScreen(),
                              ),
                            );
                          },
                        ),
                        _buildConsoleTile(
                          icon: Icons.tune,
                          title: 'Settings',
                          subtitle: 'Configure audio hub preferences',
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => const SettingsScreen(),
                              ),
                            );
                          },
                        ),
                      ],
                    );
                  },
                ),
              ),

              const SizedBox(height: 20),

              // Bottom Action Bar: Side-by-Side Scan Buttons
              Row(
                children: [
                  Expanded(
                    child: _buildActionButton(
                      icon: Icons.bluetooth_searching,
                      label: 'Scan Devices',
                      onPressed: _scanDevices,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: _buildActionButton(
                      icon: Icons.radar,
                      label: 'Scan Speakers',
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const DevicesScreen(),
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

  Widget _buildStatusHeader() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      decoration: BoxDecoration(
        color: Colors.grey[900]!.withValues(alpha: 0.45),
        border: Border.all(color: Colors.grey[800]!),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: bluetoothEnabled ? Colors.white : Colors.amber,
                width: 1.5,
              ),
            ),
            child: Icon(
              bluetoothEnabled
                  ? Icons.bluetooth_connected
                  : Icons.bluetooth_disabled,
              color: bluetoothEnabled ? Colors.white : Colors.amber,
              size: 24,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'BLUETOOTH ADAPTER STATUS',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 13,
                    letterSpacing: 1.2,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  bluetoothEnabled
                      ? ' Adapter Active . Ready to pair audio devices'
                      : 'Bluetooth Disabled . Simulation mode available on Windows',
                  style: TextStyle(
                    color: bluetoothEnabled ? Colors.grey[400] : Colors.amber,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
          OutlinedButton(
            style: OutlinedButton.styleFrom(
              foregroundColor: Colors.white,
              side: const BorderSide(color: Colors.white),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            onPressed: _checkBluetooth,
            child: const Text('Refresh'),
          ),
        ],
      ),
    );
  }

  Widget _buildConsoleTile({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
    bool accent = false,
  }) {
    return TvFocusable(
      autofocus: accent,
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        decoration: BoxDecoration(
          color: Colors.black,
          border: Border.all(
            color: accent ? Colors.white : Colors.grey[800]!,
            width: accent ? 1.5 : 1,
          ),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            Icon(icon, color: Colors.white, size: 28),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 17,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: Colors.grey[500],
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(
              Icons.arrow_forward_ios,
              color: Colors.white,
              size: 16,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActionButton({
    required IconData icon,
    required String label,
    required VoidCallback onPressed,
  }) {
    return OutlinedButton.icon(
      style: OutlinedButton.styleFrom(
        foregroundColor: Colors.white,
        backgroundColor: Colors.black,
        padding: const EdgeInsets.symmetric(vertical: 16),
        side: const BorderSide(color: Colors.white, width: 1.5),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
        ),
      ),
      onPressed: onPressed,
      icon: Icon(icon, size: 18),
      label: Text(
        label,
        style: const TextStyle(
          fontSize: 14,
          letterSpacing: 0.8,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }
}
