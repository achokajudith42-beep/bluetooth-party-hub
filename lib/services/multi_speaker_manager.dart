import 'package:flutter/foundation.dart';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import '../models/speaker.dart';
import 'real_bluetooth_service.dart';

class MultiSpeakerManager extends ChangeNotifier {
  static final MultiSpeakerManager _instance = MultiSpeakerManager._internal();
  factory MultiSpeakerManager() => _instance;
  MultiSpeakerManager._internal();

  final RealBluetoothService _bt = RealBluetoothService();
  final Map<String, Speaker> _connectedSpeakers = {};
  final Map<String, BluetoothDevice> _bleHandles = {};

  List<Speaker> get connectedSpeakers => _connectedSpeakers.values.toList();
  int get connectedCount => _connectedSpeakers.length;

  bool isConnected(String id) => _connectedSpeakers.containsKey(id);

  /// Saves the BluetoothDevice handle found during scan so CONNECT can use it later
  void registerBleHandle(String id, BluetoothDevice device) {
  _bleHandles[id] = device;
}

  Future<bool> toggleConnection(Speaker speaker, {BluetoothDevice? bleDevice}) async {
    if (isConnected(speaker.id)) {
      await _bt.disconnectSpeaker(
        name: speaker.name,
        bleDevice: _bleHandles[speaker.id] ?? bleDevice,
      );
      _connectedSpeakers.remove(speaker.id);
      _bleHandles.remove(speaker.id);
      notifyListeners();
      return false;
    } else {
      final ok = await _bt.connectSpeaker(
        id: speaker.id,
        name: speaker.name,
        bleDevice: bleDevice,
      );
      if (ok) {
        if (bleDevice != null) {
          _bleHandles[speaker.id] = bleDevice;
        }
        _connectedSpeakers[speaker.id] = Speaker(
          id: speaker.id,
          name: speaker.name,
          connected: true,
          batteryLevel: speaker.batteryLevel,
          signalStrength: speaker.signalStrength,
        );
        notifyListeners();
      }
      return ok;
    }
  }
}
