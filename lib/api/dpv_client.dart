import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:http/http.dart' as http;
import 'package:http/io_client.dart';

import '../models/dpv_settings.dart';
import '../models/dpv_status.dart';
import '../l10n/l10n.dart';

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
        _http = httpClient ?? _createClient(),
        _socketWrites = httpClient == null;

  static const defaultBaseUrl = 'http://4.3.2.1';
  static const _connectTimeout = Duration(seconds: 4);

  final http.Client _http;

  /// Whether requests that need one TCP write use a raw socket. Injected
  /// clients (tests) receive every request instead.
  final bool _socketWrites;
  String _baseUrl;
  Future<void> _queueTail = Future.value();

  String get baseUrl => _baseUrl;

  set baseUrl(String value) => _baseUrl = normalizeBaseUrl(value);

  static http.Client _createClient() {
    final inner = HttpClient()
      ..idleTimeout = Duration.zero
      ..connectionTimeout = _connectTimeout;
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
    bool oneWrite = false,
  }) {
    return _serialized(() async {
      if (expectedBaseUrl != null && _baseUrl != expectedBaseUrl) {
        throw DpvApiException(l10n.addressChanged);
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
        if (oneWrite && _socketWrites) {
          return await _sendInOneWrite(request, timeout);
        }
        final streamed = await _http.send(request).timeout(timeout);
        final response =
            await http.Response.fromStream(streamed).timeout(timeout);
        return response;
      } on TimeoutException {
        throw DpvApiException(l10n.timeout(uri.host));
      } on SocketException catch (e) {
        throw DpvApiException(l10n.noConnectionTo(uri.host, e.message));
      } on http.ClientException catch (e) {
        throw DpvApiException(l10n.connectionError(e.message));
      }
    });
  }

  /// Sends header and body with a single socket write. Firmware up to at
  /// least 3.0.17 busy-waits in `/api/firmware/update` when the body arrives
  /// in a separate TCP segment (as dart:io sends it), which trips the
  /// controller's task watchdog and restarts it.
  Future<http.Response> _sendInOneWrite(
    http.Request request,
    Duration timeout,
  ) async {
    final uri = request.url;
    final socket = await Socket.connect(
      uri.host,
      uri.port,
      timeout: _connectTimeout,
    );
    try {
      final head = StringBuffer()
        ..write('${request.method} ${uri.path}')
        ..write(uri.hasQuery ? '?${uri.query}' : '')
        ..write(' HTTP/1.1\r\n')
        ..write('Host: ${uri.host}${uri.port == 80 ? '' : ':${uri.port}'}\r\n');
      request.headers.forEach((name, value) => head.write('$name: $value\r\n'));
      head.write('\r\n');
      socket.add([...latin1.encode(head.toString()), ...request.bodyBytes]);
      await socket.flush().timeout(timeout);
      // The controller restarts right after a successful update without
      // closing the connection, so stop as soon as the response is complete.
      final received = BytesBuilder(copy: false);
      final done = Completer<http.Response>();
      final subscription = socket.listen(
        (chunk) {
          received.add(chunk);
          try {
            final response = parseRawResponse(
              received.toBytes(),
              request,
              closed: false,
            );
            if (response != null && !done.isCompleted) done.complete(response);
          } catch (e, st) {
            if (!done.isCompleted) done.completeError(e, st);
          }
        },
        onError: (Object e, StackTrace st) {
          if (!done.isCompleted) done.completeError(e, st);
        },
        onDone: () {
          if (done.isCompleted) return;
          try {
            done.complete(
              parseRawResponse(received.toBytes(), request, closed: true),
            );
          } catch (e, st) {
            done.completeError(e, st);
          }
        },
        cancelOnError: true,
      );
      try {
        return await done.future.timeout(timeout);
      } finally {
        await subscription.cancel();
      }
    } finally {
      socket.destroy();
    }
  }

  /// Parses an HTTP/1.x response. Returns null while it is incomplete and
  /// the server may still send more ([closed] is false).
  static http.Response? parseRawResponse(
    List<int> bytes,
    http.BaseRequest request, {
    required bool closed,
  }) {
    final split = _indexOfHeaderEnd(bytes);
    if (split < 0) {
      if (!closed) return null;
      throw http.ClientException(
        'Connection closed before full header was received',
      );
    }
    final lines = latin1.decode(bytes.sublist(0, split)).split('\r\n');
    final status = RegExp(r'^HTTP/1\.[01] (\d{3})').firstMatch(lines.first);
    if (status == null) throw http.ClientException('Invalid HTTP status line');
    var body = bytes.sublist(split + 4);
    var complete = closed;
    for (final line in lines.skip(1)) {
      final colon = line.indexOf(':');
      if (colon > 0 &&
          line.substring(0, colon).trim().toLowerCase() == 'content-length') {
        final length = int.tryParse(line.substring(colon + 1).trim());
        if (length == null) {
          throw http.ClientException('Invalid Content-Length');
        }
        if (length > body.length) {
          if (!closed) return null;
          throw http.ClientException(
            'Connection closed before full body was received',
          );
        }
        body = body.sublist(0, length);
        complete = true;
      }
    }
    if (!complete) return null;
    return http.Response.bytes(body, int.parse(status[1]!), request: request);
  }

  static int _indexOfHeaderEnd(List<int> bytes) {
    for (var i = 0; i + 3 < bytes.length; i++) {
      if (bytes[i] == 13 &&
          bytes[i + 1] == 10 &&
          bytes[i + 2] == 13 &&
          bytes[i + 3] == 10) {
        return i;
      }
    }
    return -1;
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
      throw DpvApiException(l10n.invalidReply);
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
    bool oneWrite = false,
  }) async {
    final json = _decode(await _send(
      'POST',
      path,
      body: body,
      timeout: timeout,
      expectedBaseUrl: expectedBaseUrl,
      oneWrite: oneWrite,
    ));
    if (json is! Map<String, dynamic>) {
      throw DpvApiException(l10n.invalidReply);
    }
    if (json['success'] == false) {
      throw DpvApiException('${json['error'] ?? l10n.actionFailed}');
    }
    return json;
  }

  Future<DpvStatus> getStatus(
      {Duration timeout = const Duration(seconds: 4)}) async {
    final json = await _get('/api/status', timeout: timeout);
    if (json is! Map<String, dynamic>) {
      throw DpvApiException(l10n.notDpvDevice);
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

  /// Confirms that the app still drives the motor; the device stops it after
  /// 5 s without a motor command or keepalive. Returns false when the motor no
  /// longer runs under remote control.
  Future<bool> keepMotorAlive({required Duration timeout}) async {
    final reply = await _post('/api/motor',
        body: {'enabled': true, 'action': 'keepalive'}, timeout: timeout);
    return reply['enabled'] == true;
  }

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
      throw DpvApiException(l10n.sessionUnavailable(r.statusCode),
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
      error: points.isEmpty ? (error ?? l10n.noDataRecorded) : null,
    );
  }

  /// Complete session as one CSV: the header is kept once and the comment lines
  /// (skipped rows, limits) are moved to the end.
  Future<String> getSessionGroupCsv(DpvSessionGroup session) async {
    final parts = session.dataParts;
    if (parts.isEmpty) {
      throw DpvApiException(l10n.noDataRecorded);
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
      oneWrite: true,
    );
    if (reply['success'] != true) {
      throw DpvApiException(l10n.updateNotConfirmed);
    }
  }

  /// Restarts the device into VESC bridge mode; returns the TCP port.
  Future<int> startVescBridge() async {
    final json = await _post('/api/vesc-bridge');
    return (json['port'] as num?)?.toInt() ?? 65102;
  }

  void close() => _http.close();
}
