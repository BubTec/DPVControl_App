class DPVModel {
  // System status
  final String status;
  final int uptime;
  final int totalUptime;
  final int dataPoints;
  
  // Device states
  final bool motor;
  final bool lamp;
  final bool beeper;
  final bool waterSensorFront;
  final bool waterSensorBack;
  final bool leftButton;
  final bool rightButton;
  final int lampLevel;
  final bool beeperEnabled;
  
  // Motor and electrical data
  final double erpm;
  final double batteryVoltage;
  final double motorTemperature;
  final double mosfetTemperature;
  final double current;
  final double motorCurrent;
  final double dutyCycle;
  final double rpm;
  
  // Environmental data
  final double temperature;
  final double humidity;
  
  // Connection info
  final bool isConnected;
  final String deviceAddress;
  final String deviceName;
  final String firmwareVersion;

  // Additional sensor info
  final double depth;

  final double? _batteryPercentage;
  final double? _speed;
  
  DPVModel({
    this.status = 'unknown',
    this.uptime = 0,
    this.totalUptime = 0,
    this.dataPoints = 0,
    this.motor = false,
    this.lamp = false,
    this.beeper = false,
    this.waterSensorFront = false,
    this.waterSensorBack = false,
    this.leftButton = false,
    this.rightButton = false,
    this.lampLevel = 0,
    this.beeperEnabled = false,
    this.erpm = 0.0,
    this.batteryVoltage = 0.0,
    this.motorTemperature = 0.0,
    this.mosfetTemperature = 0.0,
    this.current = 0.0,
    this.motorCurrent = 0.0,
    this.dutyCycle = 0.0,
    this.rpm = 0.0,
    this.temperature = 0.0,
    this.humidity = 0.0,
    this.isConnected = false,
    this.deviceAddress = '',
    this.deviceName = '',
    this.firmwareVersion = '0.0.0',
    this.depth = 0.0,
    double? batteryPercentage,
    double? speed,
  })  : _batteryPercentage = batteryPercentage,
        _speed = speed;
  
  // Computed properties
  double get batteryPercentage {
    if (_batteryPercentage != null) return _batteryPercentage!;
    // Assuming 48V nominal, 42V empty, 54V full
    if (batteryVoltage <= 42.0) return 0.0;
    if (batteryVoltage >= 54.0) return 100.0;
    return ((batteryVoltage - 42.0) / 12.0) * 100.0;
  }
  
  double get speed {
    if (_speed != null) return _speed!;
    // Convert RPM to approximate speed (this would need calibration)
    return rpm / 1000.0; // Simplified conversion
  }
  
  DPVModel copyWith({
    String? status,
    int? uptime,
    int? totalUptime,
    int? dataPoints,
    bool? motor,
    bool? lamp,
    bool? beeper,
    bool? waterSensorFront,
    bool? waterSensorBack,
    bool? leftButton,
    bool? rightButton,
    int? lampLevel,
    bool? beeperEnabled,
    double? erpm,
    double? batteryVoltage,
    double? motorTemperature,
    double? mosfetTemperature,
    double? current,
    double? motorCurrent,
    double? dutyCycle,
    double? rpm,
    double? temperature,
    double? humidity,
    bool? isConnected,
    String? deviceAddress,
    String? deviceName,
    String? firmwareVersion,
    double? depth,
    double? batteryPercentage,
    double? speed,
  }) {
    return DPVModel(
      status: status ?? this.status,
      uptime: uptime ?? this.uptime,
      totalUptime: totalUptime ?? this.totalUptime,
      dataPoints: dataPoints ?? this.dataPoints,
      motor: motor ?? this.motor,
      lamp: lamp ?? this.lamp,
      beeper: beeper ?? this.beeper,
      waterSensorFront: waterSensorFront ?? this.waterSensorFront,
      waterSensorBack: waterSensorBack ?? this.waterSensorBack,
      leftButton: leftButton ?? this.leftButton,
      rightButton: rightButton ?? this.rightButton,
      lampLevel: lampLevel ?? this.lampLevel,
      beeperEnabled: beeperEnabled ?? this.beeperEnabled,
      erpm: erpm ?? this.erpm,
      batteryVoltage: batteryVoltage ?? this.batteryVoltage,
      motorTemperature: motorTemperature ?? this.motorTemperature,
      mosfetTemperature: mosfetTemperature ?? this.mosfetTemperature,
      current: current ?? this.current,
      motorCurrent: motorCurrent ?? this.motorCurrent,
      dutyCycle: dutyCycle ?? this.dutyCycle,
      rpm: rpm ?? this.rpm,
      temperature: temperature ?? this.temperature,
      humidity: humidity ?? this.humidity,
      isConnected: isConnected ?? this.isConnected,
      deviceAddress: deviceAddress ?? this.deviceAddress,
      deviceName: deviceName ?? this.deviceName,
      firmwareVersion: firmwareVersion ?? this.firmwareVersion,
      depth: depth ?? this.depth,
      batteryPercentage: batteryPercentage ?? _batteryPercentage,
      speed: speed ?? _speed,
    );
  }
  
  factory DPVModel.fromJson(Map<String, dynamic> json) {
    return DPVModel(
      status: json['status'] ?? 'unknown',
      uptime: json['uptime'] ?? 0,
      totalUptime: json['totalUptime'] ?? 0,
      dataPoints: json['dataPoints'] ?? 0,
      motor: json['motor'] ?? false,
      lamp: json['lamp'] ?? false,
      beeper: json['beeper'] ?? false,
      waterSensorFront: json['waterSensorFront'] ?? false,
      waterSensorBack: json['waterSensorBack'] ?? false,
      leftButton: json['leftButton'] ?? false,
      rightButton: json['rightButton'] ?? false,
      lampLevel: json['lampLevel'] ?? 0,
      beeperEnabled: json['beeperEnabled'] ?? false,
      erpm: (json['erpm'] ?? 0).toDouble(),
      batteryVoltage: (json['batteryVoltage'] ?? 0).toDouble(),
      motorTemperature: (json['motorTemperature'] ?? 0).toDouble(),
      mosfetTemperature: (json['mosfetTemperature'] ?? 0).toDouble(),
      current: (json['current'] ?? 0).toDouble(),
      motorCurrent: (json['motorCurrent'] ?? 0).toDouble(),
      dutyCycle: (json['dutyCycle'] ?? 0).toDouble(),
      rpm: (json['rpm'] ?? 0).toDouble(),
      temperature: (json['temperature'] ?? 0).toDouble(),
      humidity: (json['humidity'] ?? 0).toDouble(),
      deviceName: json['deviceName'] ?? '',
      depth: (json['depth'] ?? 0).toDouble(),
      batteryPercentage: (json['batteryLevel'] as num?)?.toDouble(),
      speed: (json['speed'] as num?)?.toDouble(),
    );
  }
}

class DiveSession {
  final String id;
  final DateTime startTime;
  final DateTime? endTime;
  final List<SessionDataPoint> dataPoints;
  final double maxDepth;
  final double avgSpeed;
  final double maxSpeed;
  final double initialBattery;
  final double finalBattery;
  
  DiveSession({
    required this.id,
    required this.startTime,
    this.endTime,
    required this.dataPoints,
    this.maxDepth = 0.0,
    this.avgSpeed = 0.0,
    this.maxSpeed = 0.0,
    this.initialBattery = 0.0,
    this.finalBattery = 0.0,
  });
}

class SessionDataPoint {
  final DateTime timestamp;
  final double batteryPercentage;
  final double temperature;
  final double speed;
  final double depth;

  SessionDataPoint({
    required this.timestamp,
    required this.batteryPercentage,
    required this.temperature,
    required this.speed,
    required this.depth,
  });

  factory SessionDataPoint.fromJson(Map<String, dynamic> json) {
    return SessionDataPoint(
      timestamp: DateTime.parse(json['timestamp']),
      batteryPercentage: (json['batteryPercentage'] ?? 0).toDouble(),
      temperature: (json['temperature'] ?? 0).toDouble(),
      speed: (json['speed'] ?? 0).toDouble(),
      depth: (json['depth'] ?? 0).toDouble(),
    );
  }

  Map<String, dynamic> toJson() => {
        'timestamp': timestamp.toIso8601String(),
        'batteryPercentage': batteryPercentage,
        'temperature': temperature,
        'speed': speed,
        'depth': depth,
      };
}

class DPVDataPoint {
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
  final int ledBrightness;
  final int totalUptime;
  
  DPVDataPoint({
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
    required this.ledBrightness,
    required this.totalUptime,
  });
  
  factory DPVDataPoint.fromJson(Map<String, dynamic> json) {
    return DPVDataPoint(
      timestamp: json['timestamp'] ?? 0,
      tempMotor: (json['tempMotor'] ?? 0).toDouble(),
      tempMosfet: (json['tempMosfet'] ?? 0).toDouble(),
      batteryVoltage: (json['batteryVoltage'] ?? 0).toDouble(),
      current: (json['current'] ?? 0).toDouble(),
      avgMotorCurrent: (json['avgMotorCurrent'] ?? json['motorCurrent'] ?? 0).toDouble(),
      eRPM: (json['eRPM'] ?? json['erpm'] ?? 0).toDouble(),
      dutyCycle: (json['dutyCycle'] ?? 0).toDouble(),
      temperature: (json['temperature'] ?? 0).toDouble(),
      humidity: (json['humidity'] ?? 0).toDouble(),
      batteryLevel: json['batteryLevel'] ?? 0,
      leakSensorState: json['leakSensorState'] ?? 0,
      ledBrightness: json['ledBrightness'] ?? json['ledState'] ?? 0,
      totalUptime: json['totalUptime'] ?? 0,
    );
  }
  
  DateTime get dateTime => DateTime.fromMillisecondsSinceEpoch(timestamp);
}

class DPVSettings {
  // Motor and speed settings
  final int speedSteps;
  final int standbyDelaySeconds;
  final int batteryPowerMax;
  final double minSpeedPercent;
  final double maxSpeedRpm;
  final int speedUpTimeMs;
  final int speedDownTimeMs;
  final int maxTimeOverloadedMs;

  // Jam detection
  final double jamMin;
  final double jamDetectionThreshold;

  // Battery settings
  final int cellsInSeries;

  // LED bar settings
  final int ledBarNum;
  final int ledBarBrightness;
  final int ledBarBrightnessSecond;
  final int ledFrequency;

  // Lamp settings
  final int lampMaxLevels;
  final List<int> lampBrightness;

  // WiFi settings
  final String wifiSSID;
  final String wifiPassword;

  // System settings
  final bool beeperEnabled;
  final int standbyBlinkStartMinutes;
  final int standbyBlinkDurationSeconds;
  
  DPVSettings({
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
  
  factory DPVSettings.fromJson(Map<String, dynamic> json) {
    return DPVSettings(
      speedSteps: json['speedSteps'] ?? 10,
      standbyDelaySeconds: json['standbyDelaySeconds'] ?? 60,
      batteryPowerMax: json['batteryPowerMax'] ?? 40,
      minSpeedPercent: (json['minSpeedPercent'] ?? 0.38).toDouble(),
      maxSpeedRpm: (json['maxSpeedRpm'] ?? 15800).toDouble(),
      speedUpTimeMs: json['speedUpTimeMs'] ?? 3000,
      speedDownTimeMs: json['speedDownTimeMs'] ?? 500,
      maxTimeOverloadedMs: json['maxTimeOverloadedMs'] ?? 5000,
      jamMin: (json['jamMin'] ?? 0.2).toDouble(),
      jamDetectionThreshold: (json['jamDetectionThreshold'] ?? 0.5).toDouble(),
      cellsInSeries: json['cellsInSeries'] ?? 13,
      ledBarNum: json['ledBarNum'] ?? 10,
      ledBarBrightness: json['ledBarBrightness'] ?? 15,
      ledBarBrightnessSecond: json['ledBarBrightnessSecond'] ?? 3,
      ledFrequency: json['ledFrequency'] ?? 960,
      lampMaxLevels: json['lampMaxLevels'] ?? 3,
      lampBrightness: (json['lampBrightness'] as List<dynamic>? ?? [0, 50, 200, 0, 0, 0, 0, 0, 0, 0])
          .map((e) => e as int)
          .toList(),
      wifiSSID: json['wifiSSID'] ?? 'DPVControl',
      wifiPassword: json['wifiPassword'] ?? 'DPVControl',
      beeperEnabled: json['beeperEnabled'] ?? true,
      standbyBlinkStartMinutes: json['standbyBlinkStartMinutes'] ?? 15,
      standbyBlinkDurationSeconds: json['standbyBlinkDurationSeconds'] ?? 10,
    );
  }
  
  Map<String, dynamic> toJson() {
    return {
      'speedSteps': speedSteps,
      'standbyDelaySeconds': standbyDelaySeconds,
      'batteryPowerMax': batteryPowerMax,
      'minSpeedPercent': minSpeedPercent,
      'maxSpeedRpm': maxSpeedRpm,
      'speedUpTimeMs': speedUpTimeMs,
      'speedDownTimeMs': speedDownTimeMs,
      'maxTimeOverloadedMs': maxTimeOverloadedMs,
      'jamMin': jamMin,
      'jamDetectionThreshold': jamDetectionThreshold,
      'cellsInSeries': cellsInSeries,
      'ledBarNum': ledBarNum,
      'ledBarBrightness': ledBarBrightness,
      'ledBarBrightnessSecond': ledBarBrightnessSecond,
      'ledFrequency': ledFrequency,
      'lampMaxLevels': lampMaxLevels,
      'lampBrightness': lampBrightness,
      'wifiSSID': wifiSSID,
      'wifiPassword': wifiPassword,
      'beeperEnabled': beeperEnabled,
      'standbyBlinkStartMinutes': standbyBlinkStartMinutes,
      'standbyBlinkDurationSeconds': standbyBlinkDurationSeconds,
    };
  }
}

class DPVVersion {
  final String firmware;
  final String hardware;
  final String api;
  final String buildDate;
  final String gitCommit;
  
  DPVVersion({
    required this.firmware,
    required this.hardware,
    required this.api,
    required this.buildDate,
    required this.gitCommit,
  });
  
  factory DPVVersion.fromJson(Map<String, dynamic> json) {
    return DPVVersion(
      firmware: json['firmware'] ?? json['version'] ?? 'Unknown',
      hardware: json['hardware'] ?? 'Unknown',
      api: json['api'] ?? 'Unknown',
      buildDate: json['buildDate'] ?? 'Unknown',
      gitCommit: json['gitCommit'] ?? 'Unknown',
    );
  }
} 