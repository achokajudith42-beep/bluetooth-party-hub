import 'dart:io';
import '../models/speaker.dart';
import '../models/speaker_group.dart';
import 'real_bluetooth_service.dart';

class GroupService {
  Future<List<SpeakerGroup>> loadRealGroups() async {
    final realBt = RealBluetoothService();
    final List<Speaker> liveSpeakers = [];

    // Include paired/connected Windows Classic Bluetooth devices (ilink, RBT-SPEAKER).
    if (Platform.isWindows) {
      final classic = await realBt.getWindowsClassicDevices();
      for (final item in classic) {
        final name = item['name'].toString();
        final id = item['id'].toString();
        if (!liveSpeakers.any(
            (s) => s.id == id || s.name.toLowerCase() == name.toLowerCase())) {
          liveSpeakers.add(
            Speaker(
              id: id,
              name: name,
              connected: item['isConnected'] == true,
              batteryLevel: 100,
              signalStrength: 90,
            ),
          );
        }
      }
    }

    return [
      SpeakerGroup(
        name: 'Party Group',
        speakers: liveSpeakers,
      ),
    ];
  }

  List<SpeakerGroup> getGroups() {
    return [
      const SpeakerGroup(
        name: 'Party Group',
        speakers: [],
      ),
    ];
  }
}
