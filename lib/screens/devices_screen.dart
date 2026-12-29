import 'package:material_ui/material_ui.dart';
import '../models/speaker.dart';
import 'speaker_control_screen.dart';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import 'dart:io';
import '../services/real_bluetooth_service.dart';
import '../services/multi_speaker_manager.dart';



class DevicesScreen extends StatefulWidget {
 const DevicesScreen({super.key});

 @override
 State<DevicesScreen> createState() =>
     _DevicesScreenState();
}

class _DevicesScreenState
    extends State<DevicesScreen> {

          List<Speaker> speakers = [];
          
  

         int get connectedCount => 
         speakers.where((s) => s.connected).length;

      @override
      void initState() {
        super.initState();
        _loadSpeakers();
      }
        String _resolveSpeakerName(BluetoothDevice device) {
    if (device.platformName.isNotEmpty) return device.platformName;
    if (device.advName.isNotEmpty) return device.advName;
    return 'Bluetooth Audio Device';
  }
    bool isScanning = false;
  String? connectingSpeakerId;


  Future<void> _loadSpeakers() async {
     setState(() => isScanning = true);
 try {

    final realBt = RealBluetoothService();
    final manager = MultiSpeakerManager();
    await FlutterBluePlus.startScan(timeout: const Duration(seconds: 5));
    final List<ScanResult> scanResults = await FlutterBluePlus.scanResults.first;

    final List<Speaker> loaded = scanResults.map((r) {
      final id = r.device.remoteId.str;
      manager.registerBleHandle(id, r.device);
      

      return Speaker(
        id: id,
        name: _resolveSpeakerName(r.device),
        connected: manager.isConnected(id),
      );
    }).toList();

    if (Platform.isWindows) {
      final classic = await realBt.getWindowsClassicDevices();
      for (final item in classic) {
        final name = item['name'].toString();
        final id = item['id'].toString();
        if (!loaded.any(
            (s) => s.id == id || s.name.toLowerCase() == name.toLowerCase())) {
          loaded.add(Speaker(
            id: id,
            name: name,
            connected:manager.isConnected(id),
          ));
        }
      }
    }

    if (!mounted) return;
    setState(() {
      speakers = loaded;
    });
   } finally {
   if (mounted) {
     setState(() => isScanning = false);
   }
 }
  }


    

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
                   'NEARBY SPEAKERS',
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
                      'CONNECTED: $connectedCount/${speakers.length}',
                      style: TextStyle( 
                        fontSize: 12,
                        letterSpacing: 1,
                        color: connectedCount > 0 ? Colors.white : Colors.grey[400],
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
                  border: BoxBorder.all(color: Colors.white, width: 1.5),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Column(
                  children: [
                    Expanded(
                      child: speakers.isEmpty 
                      ? Center(
                        child: Text(
                          'NO SPEAKERS DETECTED',
                          style: TextStyle( 
                            color: Colors.grey[500],
                            letterSpacing: 1.5,
                            fontSize: 14,
                          ),
                        ),
                      )
                      : ListView.separated(
                        itemCount: speakers.length,
                        separatorBuilder: (context, index) => const SizedBox(height: 14),
                        itemBuilder: (context, index) { 
                          final speaker = speakers[index];
                          return InkWell(
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute( 
                                  builder: (context) => SpeakerControlScreen(
                                    speaker: speaker,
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
                                color: 
                                    Colors.grey[900]!.withValues(alpha: 0.35),
                                    border:Border.all(
                                      color: speaker.connected 
                                          ? Colors.white 
                                          : Colors.grey[700]!,
                                      width: 1.5,
                                    ),
                                    borderRadius: BorderRadius.circular(12),
                              ),
                              child: Row(
                                children: [
                                  Icon(
                                    Icons.speaker_outlined,
                                    color: speaker.connected 
                                        ? Colors.white 
                                        : Colors.grey[500],
                                    size: 26,
                                  ),
                                  const SizedBox(width: 16),
                                  Expanded(
                                    child: Column( 
                                      crossAxisAlignment: 
                                          CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              speaker.name.toUpperCase(),
                                              style: const TextStyle(
                                                color: Colors.white,
                                                fontSize: 15,
                                                letterSpacing: 1.1,
                                                fontWeight: FontWeight.w600,
                                              ),
                                            ),
                                            const SizedBox(height: 4),
                                            Text(
                                              'ID: ${speaker.id}',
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
                                      foregroundColor: speaker.connected
                                          ? Colors.black 
                                          : Colors.white,
                                      backgroundColor: speaker.connected
                                          ? Colors.white
                                          : Colors.black,
                                      side: const BorderSide(
                                        color: Colors.white,
                                        width: 1.5,
                                      ),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                    ),
                                                        onPressed: connectingSpeakerId == speaker.id
                          ? null
                          : () async {
                              setState(() => connectingSpeakerId = speaker.id);
                              final nowConnected =
                                  await MultiSpeakerManager().toggleConnection(speaker);
                              if (!mounted) return;
                              setState(() {
                                connectingSpeakerId = null;
                                speakers[index] = Speaker(
                                  id: speaker.id,
                                  name: speaker.name,
                                  connected: nowConnected,
                                  batteryLevel: speaker.batteryLevel,
                                  signalStrength: speaker.signalStrength,
                                );
                              });
                              if (!context.mounted) return;
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    nowConnected
                                        ? 'Connected to ${speaker.name}'
                                        : 'Could not reach ${speaker.name} — ensure it is powered on',
                                  ),
                                  duration: const Duration(seconds: 2),
                                ),
                              );
                            },
                      child: connectingSpeakerId == speaker.id
                          ? const SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : Text(
                              speaker.connected ? 'CONNECTED' : 'CONNECT',
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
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
                    const SizedBox(height: 16),
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton.icon(
                        style: OutlinedButton.styleFrom(
                          foregroundColor: Colors.white,
                          backgroundColor: Colors.black,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          side: const BorderSide(color: Colors.white, width: 1.5),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                                        onPressed: isScanning ? null : _loadSpeakers,
                icon: isScanning
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Icon(Icons.refresh, size: 18),
                label: Text(
                  isScanning ? 'SCANNING...' : 'RESCAN SPEAKERS',
                  style: const TextStyle(letterSpacing: 1, fontSize: 13),
                ),

                      ),
                    ),
                  ],
                ),
              ),
            ),
           );
      }
    }
