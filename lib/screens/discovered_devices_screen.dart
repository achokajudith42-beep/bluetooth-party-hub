import 'package:material_ui/material_ui.dart';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import 'device_details_screen.dart';
import '../services/real_bluetooth_service.dart';

class DiscoveredDevicesScreen extends StatefulWidget {

  final List<ScanResult> devices;

  const DiscoveredDevicesScreen({ 
    super.key,
    required this.devices,
  });

  @override
  State<DiscoveredDevicesScreen> createState() =>  
      _DiscoveredDevicesScreenState();
}

class _DiscoveredDevicesScreenState extends State<DiscoveredDevicesScreen> { 
  final RealBluetoothService _bluetoothService = RealBluetoothService();
  final Map<String, bool> connectionStatus = {};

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
          'DISCOVERED DEVICES',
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
              '${widget.devices.length} FOUND',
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
          width:double.infinity,
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: Colors.black,
            border: Border.all(color: Colors.white, width: 1.5),
            borderRadius: BorderRadius.circular(14),
          ),
          child: widget.devices.isEmpty 
              ? Center(
                child: Text(
                  'NO BLUETOOTH DEVICES IN RANGE',
                  style: TextStyle(
                    color: Colors.grey [500],
                    letterSpacing: 1.5,
                    fontSize: 14,
                  ),
                ),
              )
              : ListView.separated(  
                itemCount: widget.devices.length,
                separatorBuilder: (_, __) => const SizedBox(height: 14),
                itemBuilder: (context, index) { 
                  final result = widget.devices[index];
                  final deviceId = result.device.remoteId.toString();
                  final deviceName = result.device.platformName.isNotEmpty  
                      ? result.device.platformName 
                      : (result.advertisementData.advName.isNotEmpty 
                           ? result.advertisementData.advName 
                           : 'Unknown Device');
                  final isConnected = connectionStatus[deviceId] == true;
                  final isAuracast = _bluetoothService.isAuracastDevice(result);

                      return InkWell(
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => DeviceDetailsScreen(
                                deviceName: deviceName,
                                deviceId: deviceId,
                              ),
                            ),
                          );
                        },
                        borderRadius: BorderRadius.circular(12),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 20,
                            vertical: 16,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.grey[900]!.withValues(alpha: 0.35),
                            border: Border.all(
                              color: isConnected  
                                  ? Colors.white 
                                  : Colors.grey[700]!,
                                  width: 1.5,
                            ),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                Icons.bluetooth,
                                color: 
                                    isConnected ? Colors.white : Colors.grey[400],
                                    size: 24,
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Flexible(
                                          child: Text(
                                      deviceName.toUpperCase(),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 15,
                                        letterSpacing: 1.1,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                ),
                                if (isAuracast) ...[
                                  const SizedBox(width: 10),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 2,
                                    ),
                                    decoration: BoxDecoration(
                                      color: Colors.white,
                                      borderRadius:  
                                          BorderRadius.circular(4),
                                    ),
                                    child: const Text(
                                      'AURACAST',
                                      style: TextStyle(
                                        color: Colors.black,
                                        fontSize: 10,
                                        letterSpacing: 0.8,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ),
                                ],
                            ],
                          ),
                                    const SizedBox(height: 4),
                                    Text(
                                      'ID: $deviceId . RSSI: ${result.rssi} dBm',
                                      style: TextStyle(
                                        color: Colors.grey[500],
                                        fontSize: 12,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              OutlinedButton(
                                style: OutlinedButton.styleFrom(
                                  foregroundColor: 
                                      isConnected ? Colors.black : Colors.white,
                                  backgroundColor: 
                                      isConnected ? Colors.white : Colors.black,
                                  side: const BorderSide(  
                                    color: Colors.white,
                                    width: 1.5,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                ),
                                onPressed: () {
                                  setState(() { 
                                    connectionStatus[deviceId] = !isConnected;
                                  });
                                },
                                child: Text(
                                  isConnected ? 'CONNECTED' : 'CONNECT',
                                  style: const TextStyle( 
                                    fontSize: 12,
                                    letterSpacing: 1,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                },
              ),
        ),
      ),
    );
  }
  }