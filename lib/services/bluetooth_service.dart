import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_bluetooth_serial/flutter_bluetooth_serial.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:dpvcontrol_flutter/models/dpv_model.dart';

class BluetoothService with ChangeNotifier {
  final FlutterBluetoothSerial _bluetooth = FlutterBluetoothSerial.instance;
  BluetoothConnection? _connection;
  
  DPVModel _dpvData = DPVModel();
  bool _isConnecting = false;
  List<BluetoothDevice> _devicesList = [];
  
  // Getters
  DPVModel get dpvData => _dpvData;
  bool get isConnected => _dpvData.isConnected;
  bool get isConnecting => _isConnecting;
  List<BluetoothDevice> get devicesList => _devicesList;
  
  BluetoothService() {
    _initBluetooth();
  }
  
  Future<void> _initBluetooth() async {
    // Request location permission as it's required for Bluetooth scanning
    await Permission.location.request();
    await Permission.bluetooth.request();
    await Permission.bluetoothConnect.request();
    await Permission.bluetoothScan.request();
    
    // Start discovery and update device list
    await _bluetooth.requestEnable();
    await discoverDevices();
  }
  
  Future<void> discoverDevices() async {
    _devicesList = [];
    
    try {
      bool? isEnabled = await _bluetooth.isEnabled;
      
      if (isEnabled ?? false) {
        await _bluetooth.requestDiscoverable(60);
        
        _bluetooth.startDiscovery().listen((result) {
          final device = result.device;
          if (!_devicesList.any((d) => d.address == device.address)) {
            _devicesList.add(device);
            notifyListeners();
          }
        });
      }
    } catch (e) {
      debugPrint('Error discovering devices: $e');
    }
  }
  
  Future<bool> connectToDevice(BluetoothDevice device) async {
    if (_connection != null) {
      await disconnectDevice();
    }
    
    _isConnecting = true;
    notifyListeners();
    
    try {
      _connection = await BluetoothConnection.toAddress(device.address);
      
      _dpvData = _dpvData.copyWith(
        isConnected: true,
        deviceName: device.name ?? 'Unknown',
        deviceAddress: device.address,
      );
      
      _connection!.input?.listen(_onDataReceived).onDone(() {
        disconnectDevice();
      });
      
      // Start periodic ping to check connection status
      _startPingTimer();
      
      _isConnecting = false;
      notifyListeners();
      return true;
    } catch (e) {
      debugPrint('Connection error: $e');
      _isConnecting = false;
      notifyListeners();
      return false;
    }
  }
  
  Future<void> disconnectDevice() async {
    try {
      _dpvData = _dpvData.copyWith(isConnected: false);
      await _connection?.close();
      _connection = null;
      notifyListeners();
    } catch (e) {
      debugPrint('Error disconnecting: $e');
    }
  }
  
  void _onDataReceived(Uint8List data) {
    String message = utf8.decode(data);
    
    try {
      // Parse the message format from DPV
      // Example format: "BAT:85.5;TEMP:24.3;SPD:3.2;DEPTH:12.5"
      Map<String, double> values = {};
      message.split(';').forEach((part) {
        if (part.contains(':')) {
          List<String> keyValue = part.split(':');
          if (keyValue.length == 2) {
            values[keyValue[0]] = double.tryParse(keyValue[1]) ?? 0.0;
          }
        }
      });
      
      _dpvData = _dpvData.copyWith(
        batteryPercentage: values['BAT'] ?? _dpvData.batteryPercentage,
        temperature: values['TEMP'] ?? _dpvData.temperature,
        speed: values['SPD'] ?? _dpvData.speed,
        depth: values['DEPTH'] ?? _dpvData.depth,
      );
      
      notifyListeners();
    } catch (e) {
      debugPrint('Error parsing data: $e');
    }
  }
  
  Future<void> sendCommand(String command) async {
    if (_connection?.isConnected ?? false) {
      try {
        _connection!.output.add(utf8.encode('$command\r\n'));
        await _connection!.output.allSent;
      } catch (e) {
        debugPrint('Error sending command: $e');
        await disconnectDevice();
      }
    }
  }
  
  Timer? _pingTimer;
  
  void _startPingTimer() {
    _pingTimer?.cancel();
    _pingTimer = Timer.periodic(const Duration(seconds: 5), (timer) {
      if (_connection?.isConnected ?? false) {
        sendCommand('PING');
      } else {
        timer.cancel();
        disconnectDevice();
      }
    });
  }
  
  @override
  void dispose() {
    disconnectDevice();
    _pingTimer?.cancel();
    super.dispose();
  }
} 