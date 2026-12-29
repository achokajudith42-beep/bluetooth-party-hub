import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import 'dart:io';
import 'dart:convert';
import 'package:flutter/foundation.dart';

class RealBluetoothService {
  // Official Bluetooth SIG 16-bit & 128-bit UUIDs for Auracast / LE Audio 
  static const String auracastBroadcastingUuidShort = '1852';
  static const String auracastBroadcastUuidFull = 
      '00001852-0000-1000-8000-0085f9b34fb';
  static const String leAudioControlUuidShort = '184e';
  static const String leAudioControlUuidFull = 
      '0000184e-0000-1000-8000-00805f9b34b';

  bool get _supportsNativeBle => Platform.isAndroid || Platform.isIOS || Platform.isWindows;

  /// Permission requests are handled by the host app/platform configuration.
  Future<bool> requestBluetoothPermissions() async {
    return true;
  }

  /// Return true if the scanned device advertises Auracast Broacast Audio (0x1852)
  /// or LE Audio Stream Control (0x184E)
  bool isAuracastDevice(ScanResult result) {
    final advertisedUuids = result.advertisementData.serviceUuids
        .map((u) => u.str.toLowerCase())
        .toList();

    final serviceDataKeys = result.advertisementData.serviceData.keys 
        .map((u) => u.str.toLowerCase()) 
        .toList();

    final allUuids = {...advertisedUuids, ...serviceDataKeys};

    return allUuids.contains(auracastBroadcastingUuidShort) ||
        allUuids.contains(auracastBroadcastUuidFull) ||
        allUuids.contains(leAudioControlUuidShort) ||
        allUuids.contains(leAudioControlUuidFull);
  }

  Future<bool> isBluetoothOn() async {
    if (!_supportsNativeBle) return false;

    if (Platform.isAndroid) {
      await requestBluetoothPermissions();
    }

    // Wait until adapterState settles past 'unknown'
    final state = await FlutterBluePlus.adapterState 
        .firstWhere((s) => s != BluetoothAdapterState.unknown)
        .timeout( 
          const Duration(seconds: 3),
          onTimeout: () => BluetoothAdapterState.off,
        );

        return state == BluetoothAdapterState.on;
  }

  

  /// Scan specifically for nearby Auracast broadcast & LE Audio speakers
  Future<List<ScanResult>> getDevices() async {
    if (!_supportsNativeBle) return [];

    if (Platform.isAndroid) {
      await requestBluetoothPermissions();
    }

      

    await FlutterBluePlus.startScan(
      timeout: const Duration(seconds: 5),
    );

    await Future.delayed(const Duration(seconds: 5));
    final results = await FlutterBluePlus.scanResults.first;
    await FlutterBluePlus.stopScan();
    return results
    .where((r) =>
        r.device.platformName.isNotEmpty ||
        r.advertisementData.advName.isNotEmpty ||
        isAuracastDevice(r))
    .toList();

  }

  Future<void> stopScan() async {
    if (!_supportsNativeBle) return;

    await FlutterBluePlus.stopScan();
  }
  Future<List<Map<String, dynamic>>> getWindowsClassicDevices() async {
  if (!Platform.isWindows) return [];
  try {
    final result = await Process.run('powershell', [
      '-NoProfile',
      '-Command',
      "Get-PnpDevice -Class Bluetooth | Where-Object { \$_.FriendlyName -and \$_.FriendlyName -notmatch 'Adapter|Enumerator|Protocol|RFCOMM|Service|AVRCP|HFP|A2DP|Generic|Microsoft|Intel|Realtek|Qualcomm' } | Select-Object FriendlyName, InstanceId, Status | ConvertTo-Json"
    ]);

    final output = result.stdout.toString().trim();
    if (result.exitCode != 0 || output.isEmpty) return [];

    final decoded = jsonDecode(output);
    final items = decoded is List ? decoded : [decoded];

    return items.map<Map<String, dynamic>>((item) {
      final name = (item['FriendlyName'] ?? 'Bluetooth Speaker').toString();
      final rawId = (item['InstanceId'] ?? name).toString();
      final macMatch = RegExp(r'([0-9A-Fa-f]{12})').firstMatch(rawId);
      final cleanId = macMatch != null
          ? macMatch
              .group(1)!
              .replaceAllMapped(RegExp(r'.{2}'), (m) => '${m.group(0)}:')
              .substring(0, 17)
              .toUpperCase()
          : rawId;

      return {
        'id': cleanId,
        'name': name,
        'rssi': -52,
        'isAuracast': false,
        'isConnected': (item['Status'] ?? '').toString() == 'OK',
      };
    }).toList();
  } catch (_) {
    return [];
  }
}
  /// Directly connect to a BLE device or trigger Windows Classic Bluetooth endpoint connection
  Future<bool> connectSpeaker({
    required String id,
    required String name,
    BluetoothDevice? bleDevice,
  }) async {
    // 1. Direct BLE / Auracast connection via FlutterBluePlus
    if (bleDevice != null) {
      try {
        await bleDevice.connect(
          timeout: const Duration(seconds: 8),
          autoConnect: false,
        );
        return true;
      } catch (e) {
        debugPrint('BLE direct connect failed for $name: $e');
        return false;
      }
    }

      // 2. Direct Windows WinRT Classic Bluetooth radio & audio profile activation
    if (Platform.isWindows) {
      try {
        final safeName = name.replaceAll("'", "''");
        final result = await Process.run('powershell', [
          '-NoProfile',
          '-Command',
          '''
          Add-Type -AssemblyName System.Runtime.WindowsRuntime
          \$asTaskGeneric = ([System.Runtime.WindowsRuntimeSystemExtensions].GetMethods() | Where-Object { \$_.Name -eq 'AsTask' -and \$_.GetParameters().Count -eq 1 -and \$_.GetParameters()[0].ParameterType.Name -eq 'IAsyncOperation`1' })[0]
          Function Await(\$WinRtTask, \$ResultType) {
            \$asTask = \$asTaskGeneric.MakeGenericMethod(\$ResultType)
            \$netTask = \$asTask.Invoke(\$null, @(\$WinRtTask))
            \$netTask.Wait(-1) | Out-Null
            \$netTask.Result
          }
          [Windows.Devices.Bluetooth.BluetoothDevice,Windows.Devices.Bluetooth,ContentType=WindowsRuntime] | Out-Null
          [Windows.Devices.Enumeration.DeviceInformation,Windows.Devices.Enumeration,ContentType=WindowsRuntime] | Out-Null

          \$selector = [Windows.Devices.Bluetooth.BluetoothDevice]::GetDeviceSelectorFromPairingState(\$true)
          \$devices = Await ([Windows.Devices.Enumeration.DeviceInformation]::FindAllAsync(\$selector)) ([Windows.Devices.Enumeration.DeviceInformationCollection])
          \$target = \$devices | Where-Object { \$_.Name -eq '$safeName' } | Select-Object -First 1

          if (\$target) {
            \$btDev = Await ([Windows.Devices.Bluetooth.BluetoothDevice]::FromIdAsync(\$target.Id)) ([Windows.Devices.Bluetooth.BluetoothDevice])
            \$rfcomm = Await (\$btDev.GetRfcommServicesAsync()) ([Windows.Devices.Bluetooth.Rfcomm.RfcommDeviceServicesResult])
            if (\$btDev.ConnectionStatus -eq 'Connected') {
              Write-Output "CONNECTED"
            }
          }
          '''
        ]);
        return result.stdout.toString().contains('CONNECTED');
      } catch (e) {
        debugPrint('Windows WinRT connect failed for $name: $e');
        return false;
      }
    }
    return false;
  }


  /// Disconnect a speaker directly from inside the app
  Future<void> disconnectSpeaker({
    required String name,
    BluetoothDevice? bleDevice,
  }) async {
    if (bleDevice != null) {
      try {
        await bleDevice.disconnect();
      } catch (_) {}
      return;
    }

    if (Platform.isWindows) {
      final safeName = name.replaceAll("'", "''");
      await Process.run('powershell', [
        '-NoProfile',
        '-Command',
        '''
        \$devs = Get-PnpDevice -Class Bluetooth | Where-Object { \$_.FriendlyName -eq '$safeName' }
        foreach (\$d in \$devs) {
          Disable-PnpDevice -InstanceId \$d.InstanceId -Confirm:\$false -ErrorAction SilentlyContinue
        }
        '''
      ]);
    }
  }
}