import 'package:flutter_blue_plus/flutter_blue_plus.dart';

class BluetoothServiceReal {

  Future<List<BluetoothDevice>> scanDevices() async {

    List<BluetoothDevice> devices = [];

    FlutterBluePlus.startScan(
      timeout: const Duration(seconds: 5),
    );

    FlutterBluePlus.scanResults.listen(
      (results) {

        for (ScanResult result in results) {

          if (!devices.contains(
            result.device,
          )) {

            devices.add(
              result.device,
            );
          }
        }
      },
    );

    await Future.delayed(
      const Duration(seconds: 6),
    );

    await FlutterBluePlus.stopScan();

    return devices;
  }
}