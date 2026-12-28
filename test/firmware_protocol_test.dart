import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:dpvcontrol_app/api/dpv_client.dart';
import 'package:flutter_test/flutter_test.dart';

/// Minimal imitation of the ESP32 web server: raw socket, one request at a time,
/// `Connection: close`, and a body that is followed by an extra CRLF while
/// Content-Length only counts the body (client.println(content) in the firmware).
class FakeDevice {
  late ServerSocket _server;
  final requests = <String>[];
  final heads = <String>[];
  int maxParallel = 0;
  int _active = 0;
  Duration delay = Duration.zero;
  bool silent = false;

  Future<void> start() async {
    _server = await ServerSocket.bind(InternetAddress.loopbackIPv4, 0);
    _server.listen(_handle);
  }

  int get port => _server.port;

  Future<void> _handle(Socket socket) async {
    _active++;
    if (_active > maxParallel) maxParallel = _active;
    final buffer = BytesBuilder();
    final done = Completer<void>();
    late StreamSubscription<List<int>> sub;
    sub = socket.listen((data) async {
      buffer.add(data);
      final text = latin1.decode(buffer.toBytes());
      final headEnd = text.indexOf('\r\n\r\n');
      if (headEnd < 0) return;
      final head = text.substring(0, headEnd);
      final match = RegExp(r'content-length:\s*(\d+)', caseSensitive: false)
          .firstMatch(head);
      final len = match == null ? 0 : int.parse(match.group(1)!);
      if (text.length - headEnd - 4 < len) return;
      heads.add(head);
      await sub.cancel();
      final requestLine = head.split('\r\n').first;
      final body = text.substring(headEnd + 4);
      requests.add('$requestLine $body'.trim());
      if (silent) return;
      if (delay > Duration.zero) await Future<void>.delayed(delay);
      final path = requestLine.split(' ')[1];
      String payload;
      var status = 200;
      if (path == '/api/status') {
        payload = '{"status":"ok","uptime":1234,"motor":false,"lampLevel":1,'
            '"batteryLevel":80,"batteryVoltage":50.5,"temperature":null,"humidity":null}';
      } else if (path == '/api/motor' && !body.contains('enabled')) {
        status = 400;
        payload = '{"success":false,"error":"Invalid motor command"}';
      } else if (path.startsWith('/api/')) {
        payload = '{"success":true}';
      } else {
        status = 302;
        payload = 'Redirecting...';
      }
      socket.write('HTTP/1.1 $status OK\r\n'
          'Content-Type: application/json\r\n'
          'Content-Length: ${utf8.encode(payload).length}\r\n'
          'Connection: close\r\n\r\n'
          '$payload\r\n');
      await socket.flush();
      await socket.close();
      _active--;
      if (!done.isCompleted) done.complete();
    }, onDone: () {
      if (!done.isCompleted) done.complete();
    });
    await done.future;
  }

  Future<void> stop() => _server.close();
}

void main() {
  late FakeDevice device;
  late DpvClient client;

  setUp(() async {
    device = FakeDevice();
    await device.start();
    client = DpvClient(baseUrl: 'http://127.0.0.1:${device.port}');
  });

  tearDown(() async {
    client.close();
    await device.stop();
  });

  test('status over a real socket with firmware-style framing', () async {
    final s = await client.getStatus();
    expect(s.batteryLevel, 80);
    expect(s.temperature, isNull);
    expect(s.lampLevel, 1);
  });

  test('many sequential requests with Connection: close work', () async {
    for (var i = 0; i < 15; i++) {
      await client.getStatus();
    }
    expect(device.requests.length, 15);
  });

  test('concurrent calls reach the device one at a time', () async {
    device.delay = const Duration(milliseconds: 30);
    await Future.wait([
      client.getStatus(),
      client.setMotorSpeed(40),
      client.setLampLevel(2),
      client.getStatus(),
    ]);
    expect(device.maxParallel, 1);
    expect(device.requests.length, 4);
  });

  test('motor command body reaches the device as JSON', () async {
    await client.setMotorSpeed(55);
    expect(device.requests.single, contains('POST /api/motor'));
    expect(device.requests.single, contains('"enabled":true'));
    expect(device.requests.single, contains('"speed":55'));
  });

  test('POST sends the Content-Length header in the case the firmware reads',
      () async {
    await client.setMotorSpeed(55);
    final bodyBytes = utf8.encode(jsonEncode({'enabled': true, 'speed': 55}));
    final head = device.heads.single;
    expect(head, contains('\r\nContent-Length: ${bodyBytes.length}\r\n'));
    expect(head, isNot(contains('\r\ncontent-length:')));
  });

  test('silent device ends in a timeout error, not a hang', () async {
    device.silent = true;
    final sw = Stopwatch()..start();
    await expectLater(
      client.getStatus(),
      throwsA(isA<DpvApiException>()),
    );
    expect(sw.elapsed, lessThan(const Duration(seconds: 8)));
  });

  test('closed port gives a connection error', () async {
    final dead = DpvClient(baseUrl: 'http://127.0.0.1:1');
    await expectLater(dead.getStatus(), throwsA(isA<DpvApiException>()));
    dead.close();
  });
}
