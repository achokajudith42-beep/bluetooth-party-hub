import 'dart:io';

import 'package:flutter_blue_plus/flutter_blue_plus.dart';

class BluetoothService {
  bool get _supportsNativeBle =>
      Platform.isAndroid || Platform.isIOS || Platform.isWindows;

  Future<List<BluetoothDevice>> scanDevices() async {
    if (!_supportsNativeBle) return [];

    final List<BluetoothDevice> devices = [];

    // Include already-paired (bonded) Bluetooth devices on Windows/Android.
    if (Platform.isAndroid || Platform.isWindows) {
      try {
        final bonded = await FlutterBluePlus.bondedDevices;
        for (final device in bonded) {
          if (!devices.any((d) => d.remoteId == device.remoteId)) {
            devices.add(device);
          }
        }
      } catch (_) {}
    }

    // Scan live for nearby Bluetooth Low Energy devices.
    await FlutterBluePlus.startScan(
      timeout: const Duration(seconds: 6),
    );

    final subscription = FlutterBluePlus.scanResults.listen((results) {
      for (final result in results) {
        if (!devices.any((d) => d.remoteId == result.device.remoteId)) {
          devices.add(result.device);
        }
      }
    });

    await Future.delayed(const Duration(seconds: 6));

    await subscription.cancel();
    await FlutterBluePlus.stopScan();

    return devices;
  }
}