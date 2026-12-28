/// Device settings (`/api/settings`).
///
/// The raw JSON map is kept and only edited keys are changed, so fields added
/// by newer firmware versions survive a round trip.
class DpvSettings {
  DpvSettings(Map<String, dynamic> raw) : _raw = Map.of(raw);

  final Map<String, dynamic> _raw;

  Map<String, dynamic> toJson() => Map.of(_raw);

  DpvSettings copy() =>
      DpvSettings((_deepCopy(_raw) as Map).cast<String, dynamic>());

  dynamic operator [](String key) => _raw[key];

  void operator []=(String key, dynamic value) => _raw[key] = value;

  bool has(String key) => _raw.containsKey(key);

  int intOf(String key, [int fallback = 0]) {
    final v = _raw[key];
    return v is num ? v.toInt() : fallback;
  }

  double doubleOf(String key, [double fallback = 0]) {
    final v = _raw[key];
    return v is num ? v.toDouble() : fallback;
  }

  bool boolOf(String key, [bool fallback = false]) {
    final v = _raw[key];
    if (v is bool) return v;
    if (v is num) return v != 0;
    return fallback;
  }

  String stringOf(String key, [String fallback = '']) {
    final v = _raw[key];
    return v is String ? v : fallback;
  }

  /// Number of lamp levels including "off".
  int get lampMaxLevels => intOf('lampMaxLevels', 3).clamp(2, 10);

  List<int> get lampBrightness {
    final v = _raw['lampBrightness'];
    final list = v is List
        ? v.map((e) => e is num ? e.toInt() : 0).toList()
        : <int>[];
    while (list.length < 10) {
      list.add(0);
    }
    return list;
  }

  static dynamic _deepCopy(dynamic v) {
    if (v is Map) {
      return v.map((k, e) => MapEntry(k, _deepCopy(e)));
    }
    if (v is List) return v.map(_deepCopy).toList();
    return v;
  }
}

/// Response of `GET /api/version`.
class DpvVersion {
  const DpvVersion(this.version);

  final String version;

  factory DpvVersion.fromJson(Map<String, dynamic> j) =>
      DpvVersion('${j['version'] ?? j['firmware'] ?? 'unknown'}');
}
