import '../l10n/l10n.dart';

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
    this.startMs = 0,
    this.endMs = 0,
    this.durationSeconds = 0,
    this.datapoints = 0,
    this.hasStats = false,
  });

  final String filename;
  final String displayName;
  final String sessionNumber;
  final String splitInfo;
  final bool isCurrent;

  /// Timestamps (ms since boot) of the first and last row, 0 without rows.
  final int startMs;
  final int endMs;
  final int durationSeconds;
  final int datapoints;

  /// False for firmware before API 1.12.0, which does not report row statistics.
  final bool hasStats;

  /// Whether the file may contain rows (unknown on older firmware).
  bool get hasData => !hasStats || datapoints > 0;

  int get partIndex => int.tryParse(splitInfo) ?? 0;

  factory DpvSession.fromJson(Map<String, dynamic> j) {
    return DpvSession(
      filename: '${j['filename'] ?? ''}',
      displayName: '${j['displayName'] ?? j['filename'] ?? ''}',
      sessionNumber: '${j['sessionNumber'] ?? ''}',
      splitInfo: '${j['splitInfo'] ?? ''}',
      isCurrent: _bool(j['isCurrent']),
      startMs: _int(j['startMs']),
      endMs: _int(j['endMs']),
      durationSeconds: _int(j['durationSeconds']),
      datapoints: _int(j['datapoints']),
      hasStats: j.containsKey('datapoints'),
    );
  }
}

/// One recorded session. The device stores long sessions in parts of 64 KiB
/// (`session_0002.bin`, `session_0002-01.bin`, ...); the UI shows them as one entry.
class DpvSessionGroup {
  DpvSessionGroup._({
    required this.key,
    required this.number,
    required this.parts,
    required this.isCurrent,
    required this.startMs,
    required this.endMs,
    required this.datapoints,
    required this.hasStats,
    required this.truncated,
  });

  /// Session number, or the file name for files without a number.
  final String key;
  final String number;

  /// Parts in recording order.
  final List<DpvSession> parts;
  final bool isCurrent;
  final int startMs;
  final int endMs;
  final int datapoints;
  final bool hasStats;

  /// The oldest parts were deleted because storage ran low (part 0 missing).
  final bool truncated;

  int get durationSeconds => ((endMs - startMs) / 1000).round().clamp(0, 1 << 31);

  /// Parts that may contain rows, in recording order.
  List<DpvSession> get dataParts => parts.where((p) => p.hasData).toList();

  bool get hasData => dataParts.isNotEmpty;

  /// Duration text as in the web UI; empty if unknown, without rows or for the
  /// live session (the device reports its duration as 0).
  String get durationText {
    if (!hasStats || isCurrent) return '';
    // A row is saved at least once a minute: a single row means less than a minute
    if (datapoints > 1) return formatSessionDuration(durationSeconds);
    if (datapoints == 1) return '< 1 min';
    return '';
  }

  String get title =>
      number.isNotEmpty ? 'Session $number' : parts.first.displayName;

  /// Full label as in the web UI, e.g. "Session 0005 · 2 h 04 min (Live)".
  String get label {
    if (number.isEmpty) return title;
    final duration = durationText;
    return '$title${duration.isNotEmpty ? ' · $duration' : ''}'
        '${isCurrent ? ' (Live)' : ''}'
        '${truncated ? ' (${l10n.truncated})' : ''}';
  }

  String get csvName => number.isNotEmpty
      ? 'session_$number.csv'
      : key.replaceAll('.bin', '.csv');

  /// Groups the files of `GET /api/sessions`; live session first, then newest first.
  static List<DpvSessionGroup> group(List<DpvSession> files) {
    final byKey = <String, List<DpvSession>>{};
    for (final f in files) {
      final key = f.sessionNumber.isNotEmpty ? f.sessionNumber : f.filename;
      byKey.putIfAbsent(key, () => []).add(f);
    }
    final list = byKey.entries.map((e) {
      final parts = e.value..sort((a, b) => a.partIndex.compareTo(b.partIndex));
      final number = parts.first.sessionNumber;
      final withRows = parts.where((p) => p.datapoints > 0).toList();
      return DpvSessionGroup._(
        key: e.key,
        number: number,
        parts: parts,
        isCurrent: parts.any((p) => p.isCurrent),
        startMs: withRows.isEmpty
            ? 0
            : withRows.map((p) => p.startMs).reduce((a, b) => a < b ? a : b),
        endMs: withRows.isEmpty
            ? 0
            : withRows.map((p) => p.endMs).reduce((a, b) => a > b ? a : b),
        datapoints: withRows.fold(0, (sum, p) => sum + p.datapoints),
        hasStats: parts.every((p) => p.hasStats),
        truncated: number.isNotEmpty && !parts.any((p) => p.splitInfo.isEmpty),
      );
    }).toList();
    list.sort((a, b) {
      if (a.isCurrent != b.isCurrent) return a.isCurrent ? -1 : 1;
      return (int.tryParse(b.number) ?? 0).compareTo(int.tryParse(a.number) ?? 0);
    });
    return list;
  }
}

/// Duration for the session list: "45 s", "12 min", "2 h 05 min".
String formatSessionDuration(int seconds) {
  if (seconds < 60) return '$seconds s';
  final minutes = seconds ~/ 60;
  if (minutes < 60) return '$minutes min';
  return '${minutes ~/ 60} h ${(minutes % 60).toString().padLeft(2, '0')} min';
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
