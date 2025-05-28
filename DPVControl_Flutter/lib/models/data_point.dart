import 'package:json_annotation/json_annotation.dart';

part 'data_point.g.dart';

@JsonSerializable()
class DataPoint {
  final int timestamp;
  final double tempMotor;
  final double tempMosfet;
  final double batteryVoltage;
  final double current;
  final double avgMotorCurrent;
  final double eRPM;
  final double dutyCycle;
  final double temperature;
  final double humidity;
  final int batteryLevel;
  final int leakSensorState;
  final int ledState;
  final int totalUptime;

  DataPoint({
    required this.timestamp,
    required this.tempMotor,
    required this.tempMosfet,
    required this.batteryVoltage,
    required this.current,
    required this.avgMotorCurrent,
    required this.eRPM,
    required this.dutyCycle,
    required this.temperature,
    required this.humidity,
    required this.batteryLevel,
    required this.leakSensorState,
    required this.ledState,
    required this.totalUptime,
  });

  factory DataPoint.fromJson(Map<String, dynamic> json) => 
      _$DataPointFromJson(json);
  
  Map<String, dynamic> toJson() => _$DataPointToJson(this);
} 