import 'package:flutter/foundation.dart';
import 'package:connectivity_plus/connectivity_plus.dart';

enum DpvConnectionState {
  connected,
  connecting,
  disconnected
}

class ConnectionStateModel extends ChangeNotifier {
  DpvConnectionState _connectionState = DpvConnectionState.disconnected;
  String _targetSsid = "DPVControl";
  bool _isWifiAvailable = false;

  DpvConnectionState get connectionState => _connectionState;
  String get targetSsid => _targetSsid;
  bool get isWifiAvailable => _isWifiAvailable;

  ConnectionStateModel() {
    _checkWifiConnection();
  }

  Future<void> _checkWifiConnection() async {
    final connectivityResult = await Connectivity().checkConnectivity();
    _isWifiAvailable = connectivityResult == ConnectivityResult.wifi;
    
    // In a real app, we would check if connected to the right SSID
    // This would require platform-specific code
    if (_isWifiAvailable) {
      _connectionState = DpvConnectionState.connected;
    } else {
      _connectionState = DpvConnectionState.disconnected;
    }
    notifyListeners();

    // Set up listener for connectivity changes
    Connectivity().onConnectivityChanged.listen((ConnectivityResult result) {
      _isWifiAvailable = result == ConnectivityResult.wifi;
      if (_isWifiAvailable) {
        _connectionState = DpvConnectionState.connected;
      } else {
        _connectionState = DpvConnectionState.disconnected;
      }
      notifyListeners();
    });
  }

  void setTargetSsid(String ssid) {
    _targetSsid = ssid;
    notifyListeners();
  }

  Future<void> connectToNetwork() async {
    _connectionState = DpvConnectionState.connecting;
    notifyListeners();
    
    // In a real app, we would attempt to connect to the specific SSID
    // This would require platform-specific code
    
    // Simulate connection
    await Future.delayed(const Duration(seconds: 2));
    final connectivityResult = await Connectivity().checkConnectivity();
    if (connectivityResult == ConnectivityResult.wifi) {
      _connectionState = DpvConnectionState.connected;
    } else {
      _connectionState = DpvConnectionState.disconnected;
    }
    notifyListeners();
  }
} 