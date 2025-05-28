import 'package:json_annotation/json_annotation.dart';

part 'system_status.g.dart';

@JsonSerializable()
class SystemStatus {
  final int uptime;
  final int totalUptime;
  final int dataPoints;
  final bool isDataloggerRunning;
  final bool waterSensorFront;
  final bool waterSensorBack;
  final bool leftButton;
  final bool rightButton;
  final int lampLevel;
  final bool beeperEnabled;

  SystemStatus({
    required this.uptime,
    required this.totalUptime,
    required this.dataPoints,
    required this.isDataloggerRunning,
    required this.waterSensorFront,
    required this.waterSensorBack,
    required this.leftButton,
    required this.rightButton,
    required this.lampLevel,
    required this.beeperEnabled,
  });

  factory SystemStatus.fromJson(Map<String, dynamic> json) => 
      _$SystemStatusFromJson(json);
  
  Map<String, dynamic> toJson() => _$SystemStatusToJson(this);
} 