double? _num(dynamic v) => v is num ? v.toDouble() : null;
int _int(dynamic v, [int fallback = 0]) => v is num ? v.toInt() : fallback;
bool _bool(dynamic v) => v is bool ? v : (v is num ? v != 0 : false);

/// Response of `GET /api/status`.
class DpvStatus {
  const DpvStatus({
    this.uptimeMs = 0,
    this.totalUptimeSeconds = 0,
    this.motorOn = false,
    this.lampLevel = 0,
    this.beeperEnabled = false,
    this.beeperActive = false,
    this.erpm = 0,
    this.leftButton = false,
    this.rightButton = false,
    this.waterFront = false,
    this.waterBack = false,
    this.leakAlarmPersistent = false,
    this.leakAlarmFront = false,
    this.leakAlarmBack = false,
    this.loggingActive = true,
    this.humidityWarning = false,
    this.storageTotalBytes = 0,
    this.storageUsedBytes = 0,
    this.batteryVoltage = 0,
    this.motorTemperature = 0,
    this.mosfetTemperature = 0,
    this.inputCurrent = 0,
    this.motorCurrent = 0,
    this.dutyCycle = 0,
    this.temperature,
    this.humidity,
    this.batteryLevel = 0,
    this.wifiMode = '',
    this.staStatus = '',
    this.apStatus = '',
    this.staSsid = '',
    this.staIp = '',
    this.apIp = '',
  });

  final int uptimeMs;
  final int totalUptimeSeconds;
  final bool motorOn;

  /// Lamp level index (0 = off, up to `lampMaxLevels - 1`).
  final int lampLevel;
  final bool beeperEnabled;
  final bool beeperActive;
  final double erpm;
  final bool leftButton;
  final bool rightButton;
  final bool waterFront;
  final bool waterBack;
  final bool leakAlarmPersistent;
  final bool leakAlarmFront;
  final bool leakAlarmBack;
  final bool loggingActive;

  /// Tail humidity warning (housing humidity above the configured threshold).
  final bool humidityWarning;
  final int storageTotalBytes;
  final int storageUsedBytes;
  final double batteryVoltage;
  final double motorTemperature;
  final double mosfetTemperature;
  final double inputCurrent;
  final double motorCurrent;

  /// Duty cycle as fraction (-1.0 .. 1.0).
  final double dutyCycle;

  /// Ambient values, null while the DHT sensor has no valid reading.
  final double? temperature;
  final double? humidity;
  final int batteryLevel;
  final String wifiMode;
  final String staStatus;
  final String apStatus;
  final String staSsid;
  final String staIp;
  final String apIp;

  bool get lampOn => lampLevel > 0;
  bool get hasLeak => waterFront || waterBack;
  bool get hasLeakAlarm =>
      leakAlarmPersistent || leakAlarmFront || leakAlarmBack;
  double get storageUsedFraction => storageTotalBytes > 0
      ? (storageUsedBytes / storageTotalBytes).clamp(0.0, 1.0)
      : 0;

  factory DpvStatus.fromJson(Map<String, dynamic> j) {
    return DpvStatus(
      uptimeMs: _int(j['uptime']),
      totalUptimeSeconds: _int(j['totalUptime']),
      motorOn: _bool(j['motor']),
      lampLevel: _int(j['lampLevel']),
      beeperEnabled: _bool(j['beeperEnabled'] ?? j['beeper']),
      beeperActive: _bool(j['beeperActive']),
      erpm: _num(j['erpm']) ?? 0,
      leftButton: _bool(j['leftButton']),
      rightButton: _bool(j['rightButton']),
      waterFront: _bool(j['waterSensorFront']),
      waterBack: _bool(j['waterSensorBack']),
      leakAlarmPersistent: _bool(j['leakAlarmPersistent']),
      leakAlarmFront: _bool(j['leakAlarmFrontPersistent']),
      leakAlarmBack: _bool(j['leakAlarmBackPersistent']),
      loggingActive: j['loggingActive'] == null ? true : _bool(j['loggingActive']),
      humidityWarning: _bool(j['humidityWarning']),
      storageTotalBytes: _int(j['storageTotalBytes']),
      storageUsedBytes: _int(j['storageUsedBytes']),
      batteryVoltage: _num(j['batteryVoltage']) ?? 0,
      motorTemperature: _num(j['motorTemperature']) ?? 0,
      mosfetTemperature: _num(j['mosfetTemperature']) ?? 0,
      inputCurrent: _num(j['current']) ?? 0,
      motorCurrent: _num(j['motorCurrent']) ?? 0,
      dutyCycle: _num(j['dutyCycle']) ?? 0,
      temperature: _num(j['temperature']),
      humidity: _num(j['humidity']),
      batteryLevel: _int(j['batteryLevel']).clamp(0, 100),
      wifiMode: '${j['wifiMode'] ?? ''}',
      staStatus: '${j['staStatus'] ?? ''}',
      apStatus: '${j['apStatus'] ?? ''}',
      staSsid: '${j['staSSID'] ?? ''}',
      staIp: '${j['staIP'] ?? ''}',
      apIp: '${j['apIP'] ?? ''}',
    );
  }
}

/// One logged data point (`GET /api/data`, `GET /api/sessions/{file}/data`).
class DpvDataPoint {
  const DpvDataPoint({
    required this.timestampMs,
    required this.tempMotor,
    required this.tempMosfet,
    required this.batteryVoltage,
    required this.current,
    required this.motorCurrent,
    required this.erpm,
    required this.dutyCycle,
    required this.temperature,
    required this.humidity,
    required this.batteryLevel,
    required this.leakFront,
    required this.leakBack,
    required this.ledBrightness,
    required this.totalUptimeSeconds,
  });

  /// Milliseconds since device boot.
  final int timestampMs;
  final double tempMotor;
  final double tempMosfet;
  final double batteryVoltage;
  final double current;
  final double motorCurrent;
  final double erpm;
  final double dutyCycle;
  final double? temperature;
  final double? humidity;
  final int batteryLevel;
  final bool leakFront;
  final bool leakBack;
  final int ledBrightness;
  final int totalUptimeSeconds;

  factory DpvDataPoint.fromJson(Map<String, dynamic> j) {
    // Older docs use leakSensorState / eRPM; the firmware sends the split names.
    final legacyLeak = _bool(j['leakSensorState']);
    return DpvDataPoint(
      timestampMs: _int(j['timestamp']),
      tempMotor: _num(j['tempMotor']) ?? 0,
      tempMosfet: _num(j['tempMosfet']) ?? 0,
      batteryVoltage: _num(j['batteryVoltage']) ?? 0,
      current: _num(j['current']) ?? 0,
      motorCurrent: _num(j['avgMotorCurrent'] ?? j['motorCurrent']) ?? 0,
      erpm: _num(j['erpm'] ?? j['eRPM']) ?? 0,
      dutyCycle: _num(j['dutyCycle']) ?? 0,
      temperature: _num(j['temperature']),
      humidity: _num(j['humidity']),
      batteryLevel: _int(j['batteryLevel']).clamp(0, 100),
      leakFront: _bool(j['leakSensorFront']) || legacyLeak,
      leakBack: _bool(j['leakSensorBack']),
      ledBrightness: _int(j['ledBrightness']),
      totalUptimeSeconds: _int(j['totalUptime']),
    );
  }
}

/// Entry of `GET /api/sessions`.
class DpvSession {
  const DpvSession({
    required this.filename,
    required this.displayName,
    required this.sessionNumber,
    required this.splitInfo,
    required this.isCurrent,
  });

  final String filename;
  final String displayName;
  final String sessionNumber;
  final String splitInfo;
  final bool isCurrent;

  factory DpvSession.fromJson(Map<String, dynamic> j) {
    return DpvSession(
      filename: '${j['filename'] ?? ''}',
      displayName: '${j['displayName'] ?? j['filename'] ?? ''}',
      sessionNumber: '${j['sessionNumber'] ?? ''}',
      splitInfo: '${j['splitInfo'] ?? ''}',
      isCurrent: _bool(j['isCurrent']),
    );
  }
}

/// Response of `GET /api/sessions/{file}/data`.
class DpvSessionData {
  const DpvSessionData({
    required this.points,
    this.durationSeconds = 0,
    this.totalDatapoints = 0,
    this.error,
  });

  final List<DpvDataPoint> points;
  final int durationSeconds;
  final int totalDatapoints;
  final String? error;

  factory DpvSessionData.fromJson(Map<String, dynamic> j) {
    final meta = (j['meta'] as Map?)?.cast<String, dynamic>() ?? const {};
    final raw = (j['data'] as List?) ?? const [];
    return DpvSessionData(
      points: raw
          .whereType<Map>()
          .map((e) => DpvDataPoint.fromJson(e.cast<String, dynamic>()))
          .toList(),
      durationSeconds: _int(meta['realDurationSeconds']),
      totalDatapoints: _int(meta['totalDatapoints']),
      error: meta['error'] as String?,
    );
  }
}
