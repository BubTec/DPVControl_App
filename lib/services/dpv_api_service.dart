import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:dpvcontrol_flutter/models/dpv_model.dart';

class DPVApiService with ChangeNotifier {
  static const String _defaultBaseUrl = 'http://192.168.4.1';
  String _baseUrl = _defaultBaseUrl;
  
  DPVModel _dpvData = DPVModel();
  DPVSettings? _settings;
  DPVVersion? _version;
  List<DPVDataPoint> _dataPoints = [];
  
  bool _isConnecting = false;
  Timer? _statusTimer;
  
  // Getters
  DPVModel get dpvData => _dpvData;
  DPVSettings? get settings => _settings;
  DPVVersion? get version => _version;
  List<DPVDataPoint> get dataPoints => _dataPoints;
  bool get isConnected => _dpvData.isConnected;
  bool get isConnecting => _isConnecting;
  String get baseUrl => _baseUrl;
  
  DPVApiService() {
    _initService();
  }
  
  void _initService() {
    // Try to connect to default device
    connectToDevice(_defaultBaseUrl);
  }
  
  Future<bool> connectToDevice(String deviceUrl) async {
    if (_statusTimer != null) {
      await disconnectDevice();
    }
    
    _isConnecting = true;
    _baseUrl = deviceUrl;
    notifyListeners();
    
    try {
      // Test connection by getting status
      final response = await http.get(
        Uri.parse('$_baseUrl/api/status'),
        headers: {'Content-Type': 'application/json'},
      ).timeout(const Duration(seconds: 5));
      
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        _dpvData = DPVModel.fromJson(data).copyWith(
          isConnected: true,
          deviceAddress: _baseUrl,
        );
        
        // Start periodic status updates
        _startStatusTimer();
        
        // Load initial data
        await _loadInitialData();
        
        _isConnecting = false;
        notifyListeners();
        return true;
      } else {
        throw Exception('HTTP ${response.statusCode}');
      }
    } catch (e) {
      debugPrint('Connection error: $e');
      _dpvData = _dpvData.copyWith(isConnected: false);
      _isConnecting = false;
      notifyListeners();
      return false;
    }
  }
  
  Future<void> disconnectDevice() async {
    _statusTimer?.cancel();
    _statusTimer = null;
    _dpvData = _dpvData.copyWith(isConnected: false);
    notifyListeners();
  }
  
  void _startStatusTimer() {
    _statusTimer?.cancel();
    _statusTimer = Timer.periodic(const Duration(seconds: 2), (timer) {
      _updateStatus();
    });
  }
  
  Future<void> _updateStatus() async {
    if (!_dpvData.isConnected) return;
    
    try {
      final response = await http.get(
        Uri.parse('$_baseUrl/api/status'),
        headers: {'Content-Type': 'application/json'},
      ).timeout(const Duration(seconds: 3));
      
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        _dpvData = DPVModel.fromJson(data).copyWith(
          isConnected: true,
          deviceAddress: _baseUrl,
          firmwareVersion: _version?.firmware ?? _dpvData.firmwareVersion,
        );
        notifyListeners();
      } else {
        throw Exception('HTTP ${response.statusCode}');
      }
    } catch (e) {
      debugPrint('Status update error: $e');
      await disconnectDevice();
    }
  }
  
  Future<void> _loadInitialData() async {
    // Load settings
    await loadSettings();
    
    // Load version info
    await loadVersion();
    
    // Load recent data points
    await loadDataPoints();
  }
  
  Future<void> loadSettings() async {
    try {
      final response = await http.get(
        Uri.parse('$_baseUrl/api/settings'),
        headers: {'Content-Type': 'application/json'},
      ).timeout(const Duration(seconds: 5));
      
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        _settings = DPVSettings.fromJson(data);
        notifyListeners();
      }
    } catch (e) {
      debugPrint('Error loading settings: $e');
    }
  }
  
  Future<void> loadVersion() async {
    try {
      final response = await http.get(
        Uri.parse('$_baseUrl/api/version'),
        headers: {'Content-Type': 'application/json'},
      ).timeout(const Duration(seconds: 5));
      
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        _version = DPVVersion.fromJson(data);
        _dpvData = _dpvData.copyWith(firmwareVersion: _version!.firmware);
        notifyListeners();
      }
    } catch (e) {
      debugPrint('Error loading version: $e');
    }
  }
  
  Future<void> loadDataPoints({int count = 60}) async {
    try {
      final response = await http.get(
        Uri.parse('$_baseUrl/api/data?count=$count'),
        headers: {'Content-Type': 'application/json'},
      ).timeout(const Duration(seconds: 5));
      
      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        _dataPoints = data.map((item) => DPVDataPoint.fromJson(item)).toList();
        notifyListeners();
      }
    } catch (e) {
      debugPrint('Error loading data points: $e');
    }
  }
  
  Future<bool> setMotorSpeed(double speed) async {
    try {
      final response = await http.post(
        Uri.parse('$_baseUrl/api/motor'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({'speed': speed}),
      ).timeout(const Duration(seconds: 3));
      
      return response.statusCode == 200;
    } catch (e) {
      debugPrint('Error setting motor speed: $e');
      return false;
    }
  }
  
  Future<bool> setLampLevel(int level) async {
    try {
      final response = await http.post(
        Uri.parse('$_baseUrl/api/lamp'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({'level': level}),
      ).timeout(const Duration(seconds: 3));
      
      return response.statusCode == 200;
    } catch (e) {
      debugPrint('Error setting lamp level: $e');
      return false;
    }
  }
  
  Future<bool> toggleBeeper() async {
    try {
      final response = await http.post(
        Uri.parse('$_baseUrl/api/beeper'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({'enabled': !_dpvData.beeperEnabled}),
      ).timeout(const Duration(seconds: 3));
      
      return response.statusCode == 200;
    } catch (e) {
      debugPrint('Error toggling beeper: $e');
      return false;
    }
  }
  
  Future<bool> updateSettings(DPVSettings newSettings) async {
    try {
      final response = await http.post(
        Uri.parse('$_baseUrl/api/settings'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode(newSettings.toJson()),
      ).timeout(const Duration(seconds: 5));
      
      if (response.statusCode == 200) {
        _settings = newSettings;
        notifyListeners();
        return true;
      }
      return false;
    } catch (e) {
      debugPrint('Error updating settings: $e');
      return false;
    }
  }
  
  Future<bool> deleteAllSessions() async {
    try {
      final response = await http.post(
        Uri.parse('$_baseUrl/api/delete-all-sessions'),
        headers: {'Content-Type': 'application/json'},
      ).timeout(const Duration(seconds: 5));
      
      return response.statusCode == 200;
    } catch (e) {
      debugPrint('Error deleting sessions: $e');
      return false;
    }
  }
  
  void setCustomBaseUrl(String url) {
    _baseUrl = url;
    notifyListeners();
  }
  
  @override
  void dispose() {
    disconnectDevice();
    super.dispose();
  }
}
