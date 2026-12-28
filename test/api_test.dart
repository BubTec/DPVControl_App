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
    expect(DpvClient.normalizeBaseUrl(' http://10.0.0.5:80/ '), 'http://10.0.0.5:80');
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
            return http.Response('{"success":false,"error":"Invalid motor command"}', 400);
          }
          return http.Response('{"success":true,"deleted":3,"port":65102}', 200);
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
      expect(jsonDecode(seen.last.body), {'enabled': true, 'action': 'speed_up'});
    });

    test('lamp uses level index', () async {
      await client.setLampLevel(2);
      expect(jsonDecode(seen.single.body), {'enabled': true, 'level': 2});
    });

    test('session filename is encoded in path', () async {
      await client.getSessionData('session_0002-02.bin').catchError((_) => DpvSessionData(points: const []));
      expect(seen.single.url.path, '/api/sessions/session_0002-02.bin/data');
    });

    test('delete all returns count, vesc bridge returns port', () async {
      expect(await client.deleteAllSessions(), 3);
      expect(await client.startVescBridge(), 65102);
    });

    test('success:false becomes exception', () async {
      final failing = DpvClient(
        baseUrl: 'http://dpv.test',
        httpClient: MockClient((_) async =>
            http.Response('{"success":false,"error":"Motor must be off"}', 409)),
      );
      expect(failing.startVescBridge(),
          throwsA(isA<DpvApiException>().having((e) => e.message, 'message', 'Motor must be off')));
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
  });
}
