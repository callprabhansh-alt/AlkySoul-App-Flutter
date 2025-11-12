import 'dart:async';
import 'package:flutter/services.dart';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import 'package:permission_handler/permission_handler.dart';

import 'DeviceName.dart';

class BluetoothHeadphoneCheck {
  static final BluetoothHeadphoneCheck _instance = BluetoothHeadphoneCheck._internal();

  factory BluetoothHeadphoneCheck() {
    return _instance;
  }

  BluetoothHeadphoneCheck._internal();

  bool _isHeadphoneConnected = false;
  List<String> _targetDeviceIds = [];
  String _connectedDeviceId = "";
  String _deviceName = "Unknown";
  bool _isInitialized = false;

  Timer? _periodicCheckTimer;
  StreamSubscription? _btStateSubscription;

  final StreamController<bool> _headphoneStatusController = StreamController<bool>.broadcast();

  Stream<bool> get headphoneStatusStream => _headphoneStatusController.stream;
  Stream<bool> get zebronicStatusStream => _headphoneStatusController.stream;

  static const _audioChannel = MethodChannel('com.yourapp.audio');

  Future<void> initialize() async {
    try {
      print("🔄 Initializing BluetoothHeadphoneCheck...");

      await _fetchDeviceIds();

      if (await _requestPermissions()) {
        bool isEnabled = await FlutterBluePlus.isSupported;
        if (!isEnabled) {
          print("❌ Bluetooth is not supported on this device.");
          _updateDeviceStatus(false);
        } else {
          BluetoothAdapterState adapterState = await FlutterBluePlus.adapterState.first;
          if (adapterState != BluetoothAdapterState.on) {
            print("❌ Bluetooth is disabled. Please enable it.");
            _updateDeviceStatus(false);
          } else {
            print("✅ Bluetooth is enabled. Starting monitoring...");
            await _checkForConnectedDevice();
          }
        }
        _startMonitoring();
        _isInitialized = true;
      } else {
        print("❌ Bluetooth permissions not granted.");
        _updateDeviceStatus(false);
      }
    } on PlatformException catch (e) {
      print('⚠️ Error initializing Bluetooth: ${e.message}');
      _updateDeviceStatus(false);
    }
  }

  bool get isInitialized => _isInitialized;

  Future<void> _fetchDeviceIds() async {
    try {
      final configData = await ApiService().fetchAppConfigData();

      if (configData.containsKey('devicename') && configData['devicename'].containsKey('name')) {
        _deviceName = configData['devicename']['name'];
      }

      if (configData.containsKey('DeviceMacId')) {
        var deviceMacIds = configData['DeviceMacId'];
        _targetDeviceIds = [];

        deviceMacIds.forEach((key, value) {
          if (key.startsWith('id') && value != null && value.toString().isNotEmpty) {
            String original = value.toString().toUpperCase();
            String withoutColons = original.replaceAll(':', '');

            _targetDeviceIds.add(original);
            if (original != withoutColons) {
              _targetDeviceIds.add(withoutColons);
            }
          }
        });
      }

      print("🛰️ Target Device Name from API: $_deviceName");
      print("🛰️ Target Device IDs from API: $_targetDeviceIds");
    } catch (e) {
      print("⚠️ Error fetching device IDs: $e");
    }
  }

  Future<bool> _requestPermissions() async {
    Map<Permission, PermissionStatus> statuses = await [
      Permission.bluetoothConnect,
      Permission.bluetoothScan,
      Permission.bluetooth,
      Permission.location,
    ].request();

    return statuses.values.every((status) => status.isGranted);
  }

  void _startMonitoring() {
    _btStateSubscription?.cancel();
    _periodicCheckTimer?.cancel();

    _btStateSubscription = FlutterBluePlus.adapterState.listen((BluetoothAdapterState state) {
      print('🔄 Bluetooth state changed: $state');
      if (state == BluetoothAdapterState.on) {
        _checkForConnectedDevice();
      } else if (state == BluetoothAdapterState.off) {
        _updateDeviceStatus(false);
        _connectedDeviceId = "";
        print('❌ Bluetooth turned OFF');
      }
    });

    _periodicCheckTimer = Timer.periodic(Duration(seconds: 1), (timer) {
      _checkForConnectedDevice();
    });

    print('ℹ️ Connection monitoring started');
  }

  Future<void> _checkForConnectedDevice() async {
    try {
      BluetoothAdapterState adapterState = await FlutterBluePlus.adapterState.first;
      if (adapterState != BluetoothAdapterState.on) {
        _updateDeviceStatus(false);
        _connectedDeviceId = "";
        return;
      }

      // Get both bonded and connected devices
      List<BluetoothDevice> bondedDevices = await FlutterBluePlus.bondedDevices;
      List<BluetoothDevice> connectedDevices = await FlutterBluePlus.connectedDevices;

      // Check native audio connection
      bool isAudioConnected = await _checkNativeAudioConnection();

      bool foundTargetDevice = false;
      String? connectedDeviceName;
      String? connectedDeviceId;

      print('🔍 === DEVICE CHECK START ===');
      print('🔍 Bonded devices: ${bondedDevices.length}');
      print('🔍 Connected devices: ${connectedDevices.length}');
      print('🔊 Native audio connected: $isAudioConnected');
      print('🎯 Target IDs from API: $_targetDeviceIds');

      // Combine bonded and connected devices (remove duplicates)
      Set<String> checkedAddresses = {};
      List<BluetoothDevice> allDevices = [...bondedDevices, ...connectedDevices];

      for (BluetoothDevice device in allDevices) {
        String addressWithColons = device.remoteId.str.toUpperCase();

        // Skip if already checked
        if (checkedAddresses.contains(addressWithColons)) continue;
        checkedAddresses.add(addressWithColons);

        String addressWithoutColons = addressWithColons.replaceAll(':', '');
        String deviceName = device.platformName.isNotEmpty
            ? device.platformName
            : (device.advName.isNotEmpty ? device.advName : "Unknown");

        print('🔍 Checking device: $deviceName');
        print('   Address (with colons): $addressWithColons');
        print('   Address (without colons): $addressWithoutColons');

        // Check if this device matches any target ID
        bool isMatch = false;
        for (String targetId in _targetDeviceIds) {
          String targetWithColons = targetId.contains(':') ? targetId : _addColonsToMac(targetId);
          String targetWithoutColons = targetId.replaceAll(':', '');

          print('   Comparing with target: $targetId');
          print('     Target with colons: $targetWithColons');
          print('     Target without colons: $targetWithoutColons');

          if (addressWithColons == targetWithColons ||
              addressWithoutColons == targetWithoutColons ||
              addressWithColons == targetId ||
              addressWithoutColons == targetId) {
            isMatch = true;
            print('   ✅ EXACT MATCH FOUND!');
            break;
          }
        }

        if (isMatch) {
          print('✅ TARGET DEVICE FOUND: $deviceName | $addressWithColons');

          // Check connection state
          var connectionState = BluetoothConnectionState.disconnected;
          try {
            connectionState = await device.connectionState.first.timeout(
              Duration(milliseconds: 500),
              onTimeout: () => BluetoothConnectionState.disconnected,
            );
          } catch (e) {
            print('   ⚠️ Could not get connection state: $e');
          }

          print('   Connection state: $connectionState');

          // Consider device connected if:
          // 1. It's in connected devices list, OR
          // 2. It's bonded AND audio is connected
          bool isDeviceConnected = connectedDevices.any((d) => d.remoteId.str.toUpperCase() == addressWithColons) ||
              (bondedDevices.any((d) => d.remoteId.str.toUpperCase() == addressWithColons) && isAudioConnected);

          print('   Is in connected list: ${connectedDevices.any((d) => d.remoteId.str.toUpperCase() == addressWithColons)}');
          print('   Is bonded: ${bondedDevices.any((d) => d.remoteId.str.toUpperCase() == addressWithColons)}');
          print('   Final decision - Connected: $isDeviceConnected');

          if (isDeviceConnected) {
            foundTargetDevice = true;
            connectedDeviceName = deviceName;
            connectedDeviceId = addressWithColons;
            _connectedDeviceId = addressWithColons;
            print('✅✅✅ TARGET DEVICE IS CONNECTED: $connectedDeviceName');
            break;
          } else {
            print('⚠️ Target device found but NOT actively connected');
          }
        }
      }

      print('🔍 === DEVICE CHECK END ===');
      print('📊 Final result: ${foundTargetDevice ? "CONNECTED ✅" : "NOT CONNECTED ❌"}');

      _updateDeviceStatus(foundTargetDevice);

      if (foundTargetDevice) {
        print('✅ Connected Device: $connectedDeviceName | ID: $connectedDeviceId');
      } else if (_isHeadphoneConnected) {
        print('❌ Device was disconnected');
        _connectedDeviceId = "";
      } else {
        print('❌ No actively connected target device');
      }
    } catch (e) {
      print('⚠️ Error checking Bluetooth devices: $e');
      _updateDeviceStatus(false);
    }
  }

  // Helper to add colons to MAC address
  String _addColonsToMac(String mac) {
    if (mac.contains(':')) return mac;
    if (mac.length != 12) return mac;

    return '${mac.substring(0, 2)}:${mac.substring(2, 4)}:${mac.substring(4, 6)}:'
        '${mac.substring(6, 8)}:${mac.substring(8, 10)}:${mac.substring(10, 12)}';
  }

  Future<bool> _checkNativeAudioConnection() async {
    try {
      final bool isConnected = await _audioChannel.invokeMethod('isBluetoothAudioConnected');
      return isConnected;
    } catch (e) {
      print('⚠️ Error checking native audio connection: $e');
      // If native check fails, assume true to not block connection
      return true;
    }
  }

  void _updateDeviceStatus(bool isConnected) {
    if (_isHeadphoneConnected != isConnected) {
      _isHeadphoneConnected = isConnected;
      _headphoneStatusController.add(isConnected);
      print('🔄 Device connection status updated: ${isConnected ? "Connected ✅" : "Disconnected ❌"}');
    }
  }

  bool get isHeadphoneConnected => _isHeadphoneConnected;
  bool get isZebronicsConnected => _isHeadphoneConnected;
  String get deviceName => _deviceName;
  List<String> get targetDeviceIds => _targetDeviceIds;
  String get connectedDeviceId => _connectedDeviceId;

  Future<void> refreshConnectionStatus() async {
    print('🔄 Manual refresh requested...');
    await _checkForConnectedDevice();
  }

  void dispose() {
    _btStateSubscription?.cancel();
    _periodicCheckTimer?.cancel();
    _headphoneStatusController.close();
    print("🛑 BluetoothHeadphoneCheck disposed.");
  }
}