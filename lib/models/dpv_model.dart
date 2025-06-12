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
  final double current;
  final double currentMotor;
  final double erpm;
  final double dutyCycle;
  final double batteryVoltage;
  final double temperature;
  final double humidity;
  
  DPVDataPoint({
    required this.timestamp,
    required this.tempMotor,
    required this.tempMosfet,
    required this.current,
    required this.currentMotor,
    required this.erpm,
    required this.dutyCycle,
    required this.batteryVoltage,
    required this.temperature,
    required this.humidity,
  });
  
  factory DPVDataPoint.fromJson(Map<String, dynamic> json) {
    return DPVDataPoint(
      timestamp: json['timestamp'] ?? 0,
      tempMotor: (json['tempMotor'] ?? 0).toDouble(),
      tempMosfet: (json['tempMosfet'] ?? 0).toDouble(),
      current: (json['current'] ?? 0).toDouble(),
      currentMotor: (json['currentMotor'] ?? 0).toDouble(),
      erpm: (json['erpm'] ?? 0).toDouble(),
      dutyCycle: (json['dutyCycle'] ?? 0).toDouble(),
      batteryVoltage: (json['batteryVoltage'] ?? 0).toDouble(),
      temperature: (json['temperature'] ?? 0).toDouble(),
      humidity: (json['humidity'] ?? 0).toDouble(),
    );
  }
  
  DateTime get dateTime => DateTime.fromMillisecondsSinceEpoch(timestamp);
}

class DPVSettings {
  final int motorMaxErpm;
  final int motorMinErpm;
  final double batteryMaxVoltage;
  final double batteryMinVoltage;
  final int lampMaxLevel;
  final bool beeperEnabled;
  final int dataLogInterval;
  final bool autoShutdownEnabled;
  final int autoShutdownTime;
  
  DPVSettings({
    required this.motorMaxErpm,
    required this.motorMinErpm,
    required this.batteryMaxVoltage,
    required this.batteryMinVoltage,
    required this.lampMaxLevel,
    required this.beeperEnabled,
    required this.dataLogInterval,
    required this.autoShutdownEnabled,
    required this.autoShutdownTime,
  });
  
  factory DPVSettings.fromJson(Map<String, dynamic> json) {
    return DPVSettings(
      motorMaxErpm: json['motorMaxErpm'] ?? 25000,
      motorMinErpm: json['motorMinErpm'] ?? 1000,
      batteryMaxVoltage: (json['batteryMaxVoltage'] ?? 54.0).toDouble(),
      batteryMinVoltage: (json['batteryMinVoltage'] ?? 42.0).toDouble(),
      lampMaxLevel: json['lampMaxLevel'] ?? 5,
      beeperEnabled: json['beeperEnabled'] ?? true,
      dataLogInterval: json['dataLogInterval'] ?? 1000,
      autoShutdownEnabled: json['autoShutdownEnabled'] ?? true,
      autoShutdownTime: json['autoShutdownTime'] ?? 300,
    );
  }
  
  Map<String, dynamic> toJson() {
    return {
      'motorMaxErpm': motorMaxErpm,
      'motorMinErpm': motorMinErpm,
      'batteryMaxVoltage': batteryMaxVoltage,
      'batteryMinVoltage': batteryMinVoltage,
      'lampMaxLevel': lampMaxLevel,
      'beeperEnabled': beeperEnabled,
      'dataLogInterval': dataLogInterval,
      'autoShutdownEnabled': autoShutdownEnabled,
      'autoShutdownTime': autoShutdownTime,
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
      firmware: json['firmware'] ?? 'Unknown',
      hardware: json['hardware'] ?? 'Unknown',
      api: json['api'] ?? 'Unknown',
      buildDate: json['buildDate'] ?? 'Unknown',
      gitCommit: json['gitCommit'] ?? 'Unknown',
    );
  }
} 