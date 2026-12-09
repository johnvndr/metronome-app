import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';

/// Manages Bluetooth Low Energy connections to wearable metronome
/// devices and foot pedals.
///
/// Supports:
/// - Discovering nearby BLE devices
/// - Connecting to wearable metronome (sends vibration pulses on beat)
/// - Connecting to BLE foot pedals (start/stop, tap tempo)
class BleMetronomeManager extends ChangeNotifier {
  // State
  bool _isScanning = false;
  bool _isConnected = false;
  BluetoothDevice? _connectedDevice;
  BluetoothCharacteristic? _vibrationCharacteristic;
  List<ScanResult> _discoveredDevices = [];

  // Getters
  bool get isScanning => _isScanning;
  bool get isConnected => _isConnected;
  BluetoothDevice? get connectedDevice => _connectedDevice;
  List<ScanResult> get discoveredDevices => _discoveredDevices;
  String get connectedDeviceName =>
      _connectedDevice?.platformName ?? 'Unknown';

  // BLE service UUIDs (customize for your wearable hardware)
  static const String _metronomeServiceUuid =
      '00001234-0000-1000-8000-00805f9b34fb';
  static const String _vibrationCharUuid =
      '00001235-0000-1000-8000-00805f9b34fb';

  StreamSubscription? _scanSubscription;

  /// Start scanning for BLE devices
  Future<void> startScan({Duration timeout = const Duration(seconds: 10)}) async {
    if (_isScanning) return;

    _isScanning = true;
    _discoveredDevices = [];
    notifyListeners();

    try {
      // Check if BLE is supported and enabled
      if (await FlutterBluePlus.isSupported == false) {
        debugPrint('BLE: Bluetooth not supported on this device');
        _isScanning = false;
        notifyListeners();
        return;
      }

      _scanSubscription = FlutterBluePlus.scanResults.listen((results) {
        _discoveredDevices = results
            .where((r) => r.device.platformName.isNotEmpty)
            .toList();
        notifyListeners();
      });

      await FlutterBluePlus.startScan(timeout: timeout);
    } catch (e) {
      debugPrint('BLE: Scan error: $e');
    } finally {
      _isScanning = false;
      notifyListeners();
    }
  }

  /// Stop scanning
  Future<void> stopScan() async {
    await FlutterBluePlus.stopScan();
    _scanSubscription?.cancel();
    _isScanning = false;
    notifyListeners();
  }

  /// Connect to a discovered device
  Future<bool> connect(BluetoothDevice device) async {
    try {
      await device.connect(timeout: const Duration(seconds: 10));
      _connectedDevice = device;
      _isConnected = true;

      // Discover services
      final services = await device.discoverServices();
      for (final service in services) {
        if (service.uuid.toString() == _metronomeServiceUuid) {
          for (final char in service.characteristics) {
            if (char.uuid.toString() == _vibrationCharUuid) {
              _vibrationCharacteristic = char;
            }
          }
        }
      }

      notifyListeners();
      return true;
    } catch (e) {
      debugPrint('BLE: Connect error: $e');
      return false;
    }
  }

  /// Disconnect from current device
  Future<void> disconnect() async {
    try {
      await _connectedDevice?.disconnect();
    } catch (e) {
      debugPrint('BLE: Disconnect error: $e');
    }
    _connectedDevice = null;
    _vibrationCharacteristic = null;
    _isConnected = false;
    notifyListeners();
  }

  /// Send a vibration pulse to the connected wearable.
  /// Called on each beat by the metronome engine.
  ///
  /// [intensity] 0-255 vibration strength
  /// [isAccent] whether this is an accented beat (stronger vibration)
  Future<void> sendBeatPulse({
    int intensity = 200,
    bool isAccent = false,
  }) async {
    if (_vibrationCharacteristic == null) return;

    final actualIntensity = isAccent ? 255 : intensity;
    final duration = isAccent ? 50 : 30; // ms

    try {
      await _vibrationCharacteristic!.write(
        [actualIntensity, duration],
        withoutResponse: true,
      );
    } catch (e) {
      debugPrint('BLE: Write error: $e');
    }
  }

  @override
  void dispose() {
    disconnect();
    _scanSubscription?.cancel();
    super.dispose();
  }
}
