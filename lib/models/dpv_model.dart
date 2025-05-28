class DPVModel {
  final double batteryPercentage;
  final double temperature;
  final double speed;
  final double depth;
  final bool isConnected;
  final String deviceName;
  final String deviceAddress;
  final String firmwareVersion;
  
  DPVModel({
    this.batteryPercentage = 0.0,
    this.temperature = 0.0,
    this.speed = 0.0,
    this.depth = 0.0,
    this.isConnected = false,
    this.deviceName = 'Unknown',
    this.deviceAddress = '',
    this.firmwareVersion = '0.0.0',
  });
  
  DPVModel copyWith({
    double? batteryPercentage,
    double? temperature,
    double? speed,
    double? depth,
    bool? isConnected,
    String? deviceName,
    String? deviceAddress,
    String? firmwareVersion,
  }) {
    return DPVModel(
      batteryPercentage: batteryPercentage ?? this.batteryPercentage,
      temperature: temperature ?? this.temperature,
      speed: speed ?? this.speed,
      depth: depth ?? this.depth,
      isConnected: isConnected ?? this.isConnected,
      deviceName: deviceName ?? this.deviceName,
      deviceAddress: deviceAddress ?? this.deviceAddress,
      firmwareVersion: firmwareVersion ?? this.firmwareVersion,
    );
  }
}

class DiveSession {
  final String id;
  final DateTime startTime;
  final DateTime? endTime;
  final List<DPVDataPoint> dataPoints;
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

class DPVDataPoint {
  final DateTime timestamp;
  final double batteryPercentage;
  final double temperature;
  final double speed;
  final double depth;
  
  DPVDataPoint({
    required this.timestamp,
    required this.batteryPercentage,
    required this.temperature,
    required this.speed,
    required this.depth,
  });
} 