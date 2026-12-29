import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:http/io_client.dart';

import '../models/dpv_settings.dart';
import '../models/dpv_status.dart';

class DpvApiException implements Exception {
  DpvApiException(this.message, {this.statusCode});

  final String message;
  final int? statusCode;

  @override
  String toString() => message;
}

/// HTTP client for the DPVControl REST API (see api-specification.yaml in the
/// firmware repository).
///
/// The firmware serves one request at a time and closes every connection, so
/// requests are strictly serialized and connections are never reused.
class DpvClient {
  DpvClient({String baseUrl = defaultBaseUrl, http.Client? httpClient})
      : _baseUrl = normalizeBaseUrl(baseUrl),
        _http = httpClient ?? _createClient();

  static const defaultBaseUrl = 'http://4.3.2.1';

  final http.Client _http;
  String _baseUrl;
  Future<void> _queueTail = Future.value();

  String get baseUrl => _baseUrl;

  set baseUrl(String value) => _baseUrl = normalizeBaseUrl(value);

  static http.Client _createClient() {
    final inner = HttpClient()
      ..idleTimeout = Duration.zero
      ..connectionTimeout = const Duration(seconds: 4);
    return IOClient(inner);
  }

  /// Accepts `4.3.2.1`, `http://4.3.2.1/`, `192.168.1.20:80` and so on.
  static String normalizeBaseUrl(String input) {
    var url = input.trim();
    if (url.isEmpty) return defaultBaseUrl;
    if (!url.contains('://')) url = 'http://$url';
    while (url.endsWith('/')) {
      url = url.substring(0, url.length - 1);
    }
    return url;
  }

  Future<T> _serialized<T>(Future<T> Function() action) {
    final completer = Completer<T>();
    final previous = _queueTail;
    _queueTail = completer.future.then<void>((_) {}, onError: (_) {});
    previous.then((_) async {
      try {
        completer.complete(await action());
      } catch (e, st) {
        completer.completeError(e, st);
      }
    });
    return completer.future;
  }

  Future<http.Response> _send(
    String method,
    String path, {
    Object? body,
    Duration timeout = const Duration(seconds: 6),
    String? expectedBaseUrl,
  }) {
    return _serialized(() async {
      if (expectedBaseUrl != null && _baseUrl != expectedBaseUrl) {
        throw DpvApiException('Die Geräteadresse hat sich geändert.');
      }
      final uri = Uri.parse('$_baseUrl$path');
      final request = http.Request(method, uri);
      if (body != null) {
        request.headers['Content-Type'] = 'application/json';
        request.body = jsonEncode(body);
        // The firmware parses header names case-sensitively and only recognizes
        // "Content-Length: ...". Dart's automatic content-length header is
        // lowercase, so send it explicitly with the byte length.
        request.headers['Content-Length'] = '${request.bodyBytes.length}';
      }
      request.headers['Connection'] = 'close';
      try {
        final streamed = await _http.send(request).timeout(timeout);
        final response =
            await http.Response.fromStream(streamed).timeout(timeout);
        return response;
      } on TimeoutException {
        throw DpvApiException('Timeout: ${uri.host} antwortet nicht');
      } on SocketException catch (e) {
        throw DpvApiException('Keine Verbindung zu ${uri.host} (${e.message})');
      } on http.ClientException catch (e) {
        throw DpvApiException('Verbindungsfehler: ${e.message}');
      }
    });
  }

  dynamic _decode(http.Response r) {
    if (r.statusCode >= 400) {
      String? error;
      try {
        final j = jsonDecode(utf8.decode(r.bodyBytes));
        if (j is Map && j['error'] is String) error = j['error'] as String;
      } catch (_) {}
      throw DpvApiException(error ?? 'HTTP ${r.statusCode}',
          statusCode: r.statusCode);
    }
    final text = utf8.decode(r.bodyBytes, allowMalformed: true).trim();
    if (text.isEmpty) return null;
    try {
      return jsonDecode(text);
    } on FormatException {
      throw DpvApiException('Ungültige Antwort vom Gerät');
    }
  }

  Future<dynamic> _get(String path,
          {Duration timeout = const Duration(seconds: 6)}) async =>
      _decode(await _send('GET', path, timeout: timeout));

  /// POST that must report `success: true`.
  Future<Map<String, dynamic>> _post(
    String path, {
    Object? body,
    Duration timeout = const Duration(seconds: 6),
    String? expectedBaseUrl,
  }) async {
    final json = _decode(await _send(
      'POST',
      path,
      body: body,
      timeout: timeout,
      expectedBaseUrl: expectedBaseUrl,
    ));
    if (json is! Map<String, dynamic>) {
      throw DpvApiException('Ungültige Antwort vom Gerät');
    }
    if (json['success'] == false) {
      throw DpvApiException('${json['error'] ?? 'Aktion fehlgeschlagen'}');
    }
    return json;
  }

  Future<DpvStatus> getStatus() async {
    final json = await _get('/api/status', timeout: const Duration(seconds: 4));
    if (json is! Map<String, dynamic>) {
      throw DpvApiException('Kein DPVControl-Gerät');
    }
    return DpvStatus.fromJson(json);
  }

  Future<DpvVersion> getVersion() async {
    final json = await _get('/api/version');
    return DpvVersion.fromJson(json as Map<String, dynamic>);
  }

  Future<List<DpvDataPoint>> getData({int count = 120}) async {
    final json = await _get('/api/data?count=$count');
    return (json as List)
        .whereType<Map>()
        .map((e) => DpvDataPoint.fromJson(e.cast<String, dynamic>()))
        .toList();
  }

  Future<DpvSettings> getSettings() async {
    final json = await _get('/api/settings');
    return DpvSettings(json as Map<String, dynamic>);
  }

  Future<void> saveSettings(DpvSettings settings) =>
      _post('/api/settings', body: settings.toJson());

  Future<void> restoreDefaultSettings() => _post('/api/settings/restore');

  /// Starts the motor at [percent] (1-100) or stops it for 0.
  Future<void> setMotorSpeed(int percent) {
    final p = percent.clamp(0, 100);
    return _post('/api/motor', body: {'enabled': p > 0, 'speed': p});
  }

  Future<void> stepMotor({required bool up}) => _post('/api/motor',
      body: {'enabled': true, 'action': up ? 'speed_up' : 'speed_down'});

  Future<void> stopMotor() =>
      _post('/api/motor', body: {'enabled': false, 'action': 'stop'});

  /// [level] is the lamp level index (0 = off).
  Future<void> setLampLevel(int level) =>
      _post('/api/lamp', body: {'enabled': level > 0, 'level': level});

  Future<void> setBeeper(bool enabled) =>
      _post('/api/beeper', body: {'enabled': enabled});

  Future<void> resetLeakAlarm({bool front = true, bool back = true}) async {
    if (front && back) {
      await _post('/api/leak-alarm/reset');
      return;
    }
    if (front) await _post('/api/leak-alarm/reset-front');
    if (back) await _post('/api/leak-alarm/reset-back');
  }

  Future<List<DpvSession>> getSessions() async {
    final json = await _get('/api/sessions', timeout: const Duration(seconds: 10));
    return (json as List)
        .whereType<Map>()
        .map((e) => DpvSession.fromJson(e.cast<String, dynamic>()))
        .toList();
  }

  Future<DpvSessionData> getSessionData(String filename) async {
    final json = await _get('/api/sessions/${Uri.encodeComponent(filename)}/data',
        timeout: const Duration(seconds: 40));
    return DpvSessionData.fromJson(json as Map<String, dynamic>);
  }

  Future<String> getSessionCsv(String filename) async {
    final r = await _send(
        'GET', '/api/sessions/${Uri.encodeComponent(filename)}/csv',
        timeout: const Duration(seconds: 90));
    if (r.statusCode != 200) {
      throw DpvApiException('Session nicht verfügbar (HTTP ${r.statusCode})',
          statusCode: r.statusCode);
    }
    return utf8.decode(r.bodyBytes, allowMalformed: true);
  }

  Future<List<DpvSessionGroup>> getSessionGroups() async =>
      DpvSessionGroup.group(await getSessions());

  /// Chart data of all parts of a session, joined in recording order.
  Future<DpvSessionData> getSessionGroupData(DpvSessionGroup session) async {
    final points = <DpvDataPoint>[];
    var total = 0;
    var duration = 0;
    String? error;
    // One request at a time: the device handles a single client connection per loop
    for (final part in session.dataParts) {
      final data = await getSessionData(part.filename);
      if (data.error != null) {
        error ??= data.error;
        continue;
      }
      points.addAll(data.points);
      total += data.totalDatapoints;
      duration += data.durationSeconds;
    }
    return DpvSessionData(
      points: points,
      // The list reports no duration for the live session; use the loaded rows instead
      durationSeconds: session.hasStats && !session.isCurrent
          ? session.durationSeconds
          : points.length > 1
              ? ((points.last.timestampMs - points.first.timestampMs) / 1000).round()
              : duration,
      totalDatapoints: total,
      error: points.isEmpty ? (error ?? 'Noch keine Daten aufgezeichnet.') : null,
    );
  }

  /// Complete session as one CSV: the header is kept once and the comment lines
  /// (skipped rows, limits) are moved to the end.
  Future<String> getSessionGroupCsv(DpvSessionGroup session) async {
    final parts = session.dataParts;
    if (parts.isEmpty) {
      throw DpvApiException('Noch keine Daten aufgezeichnet.');
    }
    var header = '';
    final rows = <String>[];
    final notes = <String>[];
    for (final part in parts) {
      final lines = (await getSessionCsv(part.filename)).split(RegExp(r'\r?\n'));
      for (var i = 0; i < lines.length; i++) {
        final line = lines[i];
        if (i == 0) {
          if (header.isEmpty) header = line;
        } else if (line.startsWith('#')) {
          notes.add(parts.length > 1 ? '$line (${part.filename})' : line);
        } else if (line.isNotEmpty) {
          rows.add(line);
        }
      }
    }
    return '${[header, ...rows, ...notes].join('\r\n')}\r\n';
  }

  /// Returns the number of deleted session files.
  Future<int> deleteAllSessions() async {
    final json = await _post('/api/delete-all-sessions',
        timeout: const Duration(seconds: 30));
    return (json['deleted'] as num?)?.toInt() ?? 0;
  }

  Future<void> reboot() => _post('/api/reboot');

  Future<void> updateFirmware(
    String url, {
    required String expectedBaseUrl,
  }) async {
    final reply = await _post(
      '/api/firmware/update',
      body: {'url': url},
      timeout: const Duration(minutes: 4),
      expectedBaseUrl: expectedBaseUrl,
    );
    if (reply['success'] != true) {
      throw DpvApiException('Das Gerät hat das Update nicht bestätigt.');
    }
  }

  /// Restarts the device into VESC bridge mode; returns the TCP port.
  Future<int> startVescBridge() async {
    final json = await _post('/api/vesc-bridge');
    return (json['port'] as num?)?.toInt() ?? 65102;
  }

  void close() => _http.close();
}
