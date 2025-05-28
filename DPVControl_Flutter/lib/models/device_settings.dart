import 'package:json_annotation/json_annotation.dart';

part 'device_settings.g.dart';

@JsonSerializable()
class DeviceSettings {
  // Motor and Speed Settings
  final int speedSteps;
  final int standbyDelaySeconds;
  final int batteryPowerMax;
  final double minSpeedPercent;
  final double maxSpeedRpm;
  final int speedUpTimeMs;
  final int speedDownTimeMs;
  final int maxTimeOverloadedMs;
  
  // Jam Detection
  final double jamMin;
  final double jamDetectionThreshold;
  
  // Battery Settings
  final int cellsInSeries;
  
  // LED Bar Settings
  final int ledBarNum;
  final int ledBarBrightness;
  final int ledBarBrightnessSecond;
  final int ledFrequency;
  
  // Lamp Settings
  final int lampMaxLevels;
  final List<int> lampBrightness;
  
  // WiFi Settings
  final String wifiSSID;
  final String wifiPassword;
  
  // System Settings
  final bool beeperEnabled;
  final int standbyBlinkStartMinutes;
  final int standbyBlinkDurationSeconds;

  DeviceSettings({
    required this.speedSteps,
    required this.standbyDelaySeconds,
    required this.batteryPowerMax,
    required this.minSpeedPercent,
    required this.maxSpeedRpm,
    required this.speedUpTimeMs,
    required this.speedDownTimeMs,
    required this.maxTimeOverloadedMs,
    required this.jamMin,
    required this.jamDetectionThreshold,
    required this.cellsInSeries,
    required this.ledBarNum,
    required this.ledBarBrightness,
    required this.ledBarBrightnessSecond,
    required this.ledFrequency,
    required this.lampMaxLevels,
    required this.lampBrightness,
    required this.wifiSSID,
    required this.wifiPassword,
    required this.beeperEnabled,
    required this.standbyBlinkStartMinutes,
    required this.standbyBlinkDurationSeconds,
  });

  factory DeviceSettings.fromJson(Map<String, dynamic> json) => 
      _$DeviceSettingsFromJson(json);
  
  Map<String, dynamic> toJson() => _$DeviceSettingsToJson(this);
} 