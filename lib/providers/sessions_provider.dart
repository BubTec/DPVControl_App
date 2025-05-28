import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:dpvcontrol_flutter/models/dpv_model.dart';

class SessionsProvider with ChangeNotifier {
  List<DiveSession> _sessions = [];
  DiveSession? _activeSession;
  
  List<DiveSession> get sessions => _sessions;
  DiveSession? get activeSession => _activeSession;
  bool get isSessionActive => _activeSession != null;
  
  SessionsProvider() {
    _loadSessions();
  }
  
  Future<void> _loadSessions() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final String? sessionsJson = prefs.getString('dive_sessions');
      
      if (sessionsJson != null) {
        final List<dynamic> decoded = jsonDecode(sessionsJson);
        _sessions = decoded.map((session) => _parseSessionFromJson(session)).toList();
        notifyListeners();
      }
    } catch (e) {
      debugPrint('Error loading sessions: $e');
    }
  }
  
  Future<void> _saveSessions() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      
      List<Map<String, dynamic>> sessionsData = _sessions.map((session) {
        return {
          'id': session.id,
          'startTime': session.startTime.toIso8601String(),
          'endTime': session.endTime?.toIso8601String(),
          'maxDepth': session.maxDepth,
          'avgSpeed': session.avgSpeed,
          'maxSpeed': session.maxSpeed,
          'initialBattery': session.initialBattery,
          'finalBattery': session.finalBattery,
          'dataPoints': session.dataPoints.map((dp) => {
            'timestamp': dp.timestamp.toIso8601String(),
            'batteryPercentage': dp.batteryPercentage,
            'temperature': dp.temperature,
            'speed': dp.speed,
            'depth': dp.depth,
          }).toList(),
        };
      }).toList();
      
      await prefs.setString('dive_sessions', jsonEncode(sessionsData));
    } catch (e) {
      debugPrint('Error saving sessions: $e');
    }
  }
  
  DiveSession _parseSessionFromJson(Map<String, dynamic> json) {
    List<DPVDataPoint> dataPoints = [];
    
    if (json['dataPoints'] != null) {
      dataPoints = (json['dataPoints'] as List).map((dp) => DPVDataPoint(
        timestamp: DateTime.parse(dp['timestamp']),
        batteryPercentage: dp['batteryPercentage'],
        temperature: dp['temperature'],
        speed: dp['speed'],
        depth: dp['depth'],
      )).toList();
    }
    
    return DiveSession(
      id: json['id'],
      startTime: DateTime.parse(json['startTime']),
      endTime: json['endTime'] != null ? DateTime.parse(json['endTime']) : null,
      dataPoints: dataPoints,
      maxDepth: json['maxDepth'] ?? 0.0,
      avgSpeed: json['avgSpeed'] ?? 0.0,
      maxSpeed: json['maxSpeed'] ?? 0.0,
      initialBattery: json['initialBattery'] ?? 0.0,
      finalBattery: json['finalBattery'] ?? 0.0,
    );
  }
  
  void startNewSession(DPVModel initialData) {
    if (_activeSession != null) {
      endCurrentSession(initialData);
    }
    
    _activeSession = DiveSession(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      startTime: DateTime.now(),
      dataPoints: [
        DPVDataPoint(
          timestamp: DateTime.now(),
          batteryPercentage: initialData.batteryPercentage,
          temperature: initialData.temperature,
          speed: initialData.speed,
          depth: initialData.depth,
        )
      ],
      initialBattery: initialData.batteryPercentage,
    );
    
    notifyListeners();
  }
  
  void addDataPoint(DPVModel data) {
    if (_activeSession == null) return;
    
    _activeSession!.dataPoints.add(DPVDataPoint(
      timestamp: DateTime.now(),
      batteryPercentage: data.batteryPercentage,
      temperature: data.temperature,
      speed: data.speed,
      depth: data.depth,
    ));
    
    notifyListeners();
  }
  
  void endCurrentSession(DPVModel finalData) {
    if (_activeSession == null) return;
    
    // Calculate session statistics
    double maxDepth = 0.0;
    double totalSpeed = 0.0;
    double maxSpeed = 0.0;
    
    for (var dp in _activeSession!.dataPoints) {
      if (dp.depth > maxDepth) maxDepth = dp.depth;
      if (dp.speed > maxSpeed) maxSpeed = dp.speed;
      totalSpeed += dp.speed;
    }
    
    double avgSpeed = _activeSession!.dataPoints.isNotEmpty
        ? totalSpeed / _activeSession!.dataPoints.length
        : 0.0;
    
    // Create a completed session
    final completedSession = DiveSession(
      id: _activeSession!.id,
      startTime: _activeSession!.startTime,
      endTime: DateTime.now(),
      dataPoints: _activeSession!.dataPoints,
      maxDepth: maxDepth,
      avgSpeed: avgSpeed,
      maxSpeed: maxSpeed,
      initialBattery: _activeSession!.initialBattery,
      finalBattery: finalData.batteryPercentage,
    );
    
    // Add to sessions list and save
    _sessions.insert(0, completedSession);
    _activeSession = null;
    _saveSessions();
    
    notifyListeners();
  }
  
  void deleteSession(String id) {
    _sessions.removeWhere((session) => session.id == id);
    _saveSessions();
    notifyListeners();
  }
} 