import 'dart:convert';

import 'package:dpvcontrol_app/api/dpv_client.dart';
import 'package:dpvcontrol_app/models/dpv_settings.dart';
import 'package:dpvcontrol_app/models/dpv_status.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  test('normalizeBaseUrl', () {
    expect(DpvClient.normalizeBaseUrl('4.3.2.1'), 'http://4.3.2.1');
    expect(
      DpvClient.normalizeBaseUrl(' http://10.0.0.5:80/ '),
      'http://10.0.0.5:80',
    );
    expect(DpvClient.normalizeBaseUrl(''), DpvClient.defaultBaseUrl);
  });

  test('status parses firmware response with null ambient values', () {
    final s = DpvStatus.fromJson({
      'status': 'ok',
      'uptime': 5000,
      'motor': true,
      'lampLevel': 2,
      'beeperEnabled': true,
      'erpm': 4087,
      'batteryVoltage': 49.4,
      'dutyCycle': 0.32,
      'temperature': null,
      'humidity': null,
      'batteryLevel': 61,
      'waterSensorFront': false,
      'leakAlarmBackPersistent': true,
      'loggingActive': false,
      'storageTotalBytes': 917504,
      'storageUsedBytes': 245760,
    });
    expect(s.motorOn, isTrue);
    expect(s.lampOn, isTrue);
    expect(s.temperature, isNull);
    expect(s.hasLeakAlarm, isTrue);
    expect(s.loggingActive, isFalse);
    expect(s.storageUsedFraction, closeTo(0.268, 0.001));
  });

  test('data point accepts firmware and legacy field names', () {
    final p = DpvDataPoint.fromJson({
      'timestamp': 10,
      'erpm': 100,
      'avgMotorCurrent': 2.5,
      'leakSensorFront': 1,
      'temperature': null,
    });
    expect(p.erpm, 100);
    expect(p.motorCurrent, 2.5);
    expect(p.leakFront, isTrue);
    expect(p.temperature, isNull);
    expect(DpvDataPoint.fromJson({'eRPM': 7}).erpm, 7);
  });

  test('settings keep unknown keys on round trip', () {
    final s = DpvSettings({'speedSteps': 10, 'futureKey': 'x'});
    final copy = s.copy()..['speedSteps'] = 12;
    expect(copy.toJson()['futureKey'], 'x');
    expect(s.intOf('speedSteps'), 10);
    expect(s.lampBrightness.length, 10);
  });

  test('settings copies do not share nested lists and maps', () {
    final original = DpvSettings({
      'nested': {
        'values': [1, 2],
      },
    });
    final copy = original.copy();
    (copy['nested']['values'] as List)[0] = 9;
    expect(original['nested']['values'], [1, 2]);
  });

  test('status clamps storage and battery percentages', () {
    final status = DpvStatus.fromJson({
      'batteryLevel': 150,
      'storageUsedBytes': 200,
      'storageTotalBytes': 100,
    });
    expect(status.batteryLevel, 100);
    expect(status.storageUsedFraction, 1.0);
    expect(DpvStatus.fromJson({'batteryLevel': -2}).batteryLevel, 0);
    expect(DpvStatus.fromJson({}).storageUsedFraction, 0);
  });

  group('raw HTTP responses', () {
    final request = http.Request('GET', Uri.parse('http://dpv.test'));

    test('waits for complete headers and body', () {
      expect(
        DpvClient.parseRawResponse(
          utf8.encode('HTTP/1.1 200'),
          request,
          closed: false,
        ),
        isNull,
      );
      expect(
        DpvClient.parseRawResponse(
          utf8.encode('HTTP/1.1 200 OK\r\nContent-Length: 5\r\n\r\nabc'),
          request,
          closed: false,
        ),
        isNull,
      );
    });

    test('uses content length and ignores trailing firmware bytes', () {
      final response = DpvClient.parseRawResponse(
        utf8.encode('HTTP/1.1 200 OK\r\nContent-Length: 3\r\n\r\nabc\r\n'),
        request,
        closed: false,
      );
      expect(response!.body, 'abc');
      expect(response.statusCode, 200);
    });

    test('rejects a truncated response after the connection closes', () {
      expect(
        () => DpvClient.parseRawResponse(
          utf8.encode('HTTP/1.1 200 OK\r\nContent-Length: 5\r\n\r\nabc'),
          request,
          closed: true,
        ),
        throwsA(isA<http.ClientException>()),
      );
    });

    test('rejects malformed status and content length', () {
      for (final payload in [
        'invalid\r\nContent-Length: 0\r\n\r\n',
        'HTTP/1.1 200 OK\r\nContent-Length: nope\r\n\r\n',
      ]) {
        expect(
          () => DpvClient.parseRawResponse(
            utf8.encode(payload),
            request,
            closed: true,
          ),
          throwsA(isA<http.ClientException>()),
        );
      }
    });
  });

  group('client requests', () {
    late List<http.Request> seen;
    late DpvClient client;

    setUp(() {
      seen = [];
      client = DpvClient(
        baseUrl: 'http://dpv.test',
        httpClient: MockClient((req) async {
          seen.add(req);
          if (req.url.path == '/api/motor' && !req.body.contains('enabled')) {
            return http.Response(
              '{"success":false,"error":"Invalid motor command"}',
              400,
            );
          }
          return http.Response(
            '{"success":true,"deleted":3,"port":65102}',
            200,
          );
        }),
      );
    });

    test('motor speed sends enabled + percent', () async {
      await client.setMotorSpeed(50);
      expect(jsonDecode(seen.single.body), {'enabled': true, 'speed': 50});
      await client.setMotorSpeed(0);
      expect(jsonDecode(seen.last.body), {'enabled': false, 'speed': 0});
    });

    test('motor speed is clamped', () async {
      await client.setMotorSpeed(500);
      expect(jsonDecode(seen.single.body)['speed'], 100);
    });

    test('stop and step actions', () async {
      await client.stopMotor();
      expect(jsonDecode(seen.last.body), {'enabled': false, 'action': 'stop'});
      await client.stepMotor(up: true);
      expect(jsonDecode(seen.last.body), {
        'enabled': true,
        'action': 'speed_up',
      });
    });

    test('lamp uses level index', () async {
      await client.setLampLevel(2);
      expect(jsonDecode(seen.single.body), {'enabled': true, 'level': 2});
    });

    test('reset selects the appropriate leak sensor endpoint', () async {
      await client.resetLeakAlarm(front: true, back: false);
      await client.resetLeakAlarm(front: false, back: true);
      await client.resetLeakAlarm();
      await client.resetLeakAlarm(front: false, back: false);
      expect(seen.map((r) => r.url.path), [
        '/api/leak-alarm/reset-front',
        '/api/leak-alarm/reset-back',
        '/api/leak-alarm/reset',
      ]);
    });

    test('session filename is encoded in path', () async {
      await client
          .getSessionData('session_0002-02.bin')
          .catchError((_) => DpvSessionData(points: const []));
      expect(seen.single.url.path, '/api/sessions/session_0002-02.bin/data');
    });

    test('delete all returns count, vesc bridge returns port', () async {
      expect(await client.deleteAllSessions(), 3);
      expect(await client.startVescBridge(), 65102);
    });

    test('success:false becomes exception', () async {
      final failing = DpvClient(
        baseUrl: 'http://dpv.test',
        httpClient: MockClient(
          (_) async => http.Response(
            '{"success":false,"error":"Motor must be off"}',
            409,
          ),
        ),
      );
      expect(
        failing.startVescBridge(),
        throwsA(
          isA<DpvApiException>().having(
            (e) => e.message,
            'message',
            'Motor must be off',
          ),
        ),
      );
    });

    test('requests are serialized', () async {
      var active = 0;
      var maxActive = 0;
      final c = DpvClient(
        baseUrl: 'http://dpv.test',
        httpClient: MockClient((_) async {
          active++;
          if (active > maxActive) maxActive = active;
          await Future<void>.delayed(const Duration(milliseconds: 20));
          active--;
          return http.Response('{"success":true}', 200);
        }),
      );
      await Future.wait([c.stopMotor(), c.setLampLevel(1), c.setBeeper(true)]);
      expect(maxActive, 1);
    });

    test('a failed request does not block the next queued request', () async {
      var attempts = 0;
      final c = DpvClient(
        baseUrl: 'http://dpv.test',
        httpClient: MockClient((_) async {
          attempts++;
          return attempts == 1
              ? http.Response('{"error":"unavailable"}', 503)
              : http.Response('{"uptime":1234}', 200);
        }),
      );
      addTearDown(c.close);
      final failed = c.getStatus();
      final next = c.getStatus();
      await expectLater(failed, throwsA(isA<DpvApiException>()));
      expect((await next).uptimeMs, 1234);
      expect(attempts, 2);
    });

    test('invalid JSON is reported as an API error', () async {
      final c = DpvClient(
        baseUrl: 'http://dpv.test',
        httpClient: MockClient((_) async => http.Response('not json', 200)),
      );
      addTearDown(c.close);
      await expectLater(
        c.getStatus(),
        throwsA(
          isA<DpvApiException>().having(
            (e) => e.message,
            'message',
            'Ungültige Antwort vom Gerät',
          ),
        ),
      );
    });

    test(
      'queued request rejects an outdated firmware update address',
      () async {
        final c = DpvClient(
          baseUrl: 'http://dpv.test',
          httpClient: MockClient(
            (_) async => http.Response('{"success":true}', 200),
          ),
        );
        addTearDown(c.close);
        await expectLater(
          c.updateFirmware(
            'https://example.test/firmware.bin',
            expectedBaseUrl: 'http://old.test',
          ),
          throwsA(
            isA<DpvApiException>().having(
              (e) => e.message,
              'message',
              'Die Geräteadresse hat sich geändert.',
            ),
          ),
        );
      },
    );
  });
}
