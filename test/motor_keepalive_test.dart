import 'dart:async';
import 'dart:convert';

import 'package:dpvcontrol_app/api/dpv_client.dart';
import 'package:dpvcontrol_app/state/device_controller.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Motor with the remote control timeout of firmware 3.0.11 and newer.
class _Device {
  _Device(this._now, this.version);

  final DateTime Function() _now;
  final String version;

  /// Received motor commands: `speed` or the action.
  final commands = <String>[];
  bool rejectStop = false;

  /// Path or motor command whose next request gets no reply.
  String? loseNext;
  DateTime? _confirmed;

  bool get motorOn {
    final confirmed = _confirmed;
    return confirmed != null &&
        _now().difference(confirmed) < const Duration(seconds: 5);
  }

  Future<http.Response> handle(http.Request request) async {
    final path = request.url.path;
    if (path != '/api/motor') {
      if (_isLost(path)) return Completer<http.Response>().future;
      return switch (path) {
        '/api/status' => http.Response('{"motor":$motorOn}', 200),
        '/api/version' => http.Response('{"version":"$version"}', 200),
        '/api/data' => http.Response('[]', 200),
        _ => http.Response('{}', 200),
      };
    }
    final body = jsonDecode(request.body) as Map<String, dynamic>;
    final command = '${body['action'] ?? 'speed'}';
    commands.add(command);
    if (_isLost(command)) return Completer<http.Response>().future;
    if (body['enabled'] != true) {
      if (rejectStop) return http.Response('', 503);
      _confirmed = null;
    } else if (command != 'keepalive' || motorOn) {
      _confirmed = _now();
    }
    return http.Response('{"success":true,"enabled":$motorOn}', 200);
  }

  bool _isLost(String name) {
    if (loseNext != name) return false;
    loseNext = null;
    return true;
  }
}

void main() {
  late _Device device;
  late DeviceController controller;

  Future<void> wait(WidgetTester tester, int seconds) async {
    for (var i = 0; i < seconds; i++) {
      await tester.pump(const Duration(seconds: 1));
    }
  }

  Future<void> startMotor(
    WidgetTester tester, {
    String version = '3.0.25',
  }) async {
    SharedPreferences.setMockInitialValues({});
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      const MethodChannel('dpvcontrol/network'),
      (_) async => true,
    );
    device = _Device(tester.binding.clock.now, version);
    controller = DeviceController(
      client: DpvClient(
        baseUrl: 'http://dpv.test',
        httpClient: MockClient(device.handle),
      ),
      autoStart: false,
    );
    await controller.connect();
    await wait(tester, 1);
    expect(controller.version?.version, version);
    expect(await controller.setMotorSpeed(50), isNull);
    expect(controller.status.motorOn, isTrue);
  }

  testWidgets('a motor started in the app runs until it is stopped', (
    tester,
  ) async {
    await startMotor(tester);
    await wait(tester, 20);
    expect(device.motorOn, isTrue);
    expect(await controller.stepMotor(up: true), isNull);
    await wait(tester, 20);
    expect(device.motorOn, isTrue);

    expect(await controller.stopMotor(), isNull);
    expect(controller.status.motorOn, isFalse);
    device.commands.clear();
    await wait(tester, 5);
    expect(device.commands, isEmpty);
    controller.dispose();
  });

  testWidgets('the motor stops while the app is in the background', (
    tester,
  ) async {
    await startMotor(tester);
    await wait(tester, 10);
    controller.setPaused(true);
    await wait(tester, 6);
    expect(device.motorOn, isFalse);

    controller.setPaused(false);
    await wait(tester, 2);
    expect(device.motorOn, isFalse);
    expect(controller.status.motorOn, isFalse);
    controller.dispose();
  });

  testWidgets('a failed stop request still ends the keepalive', (tester) async {
    await startMotor(tester);
    await wait(tester, 10);
    device.rejectStop = true;
    expect(await controller.stopMotor(), isNotNull);
    await wait(tester, 6);
    expect(device.motorOn, isFalse);
    controller.dispose();
  });

  for (final lost in ['/api/status', 'keepalive']) {
    testWidgets('one lost request does not stop the motor ($lost)', (
      tester,
    ) async {
      await startMotor(tester);
      await wait(tester, 3);
      device.loseNext = lost;
      await wait(tester, 10);
      expect(device.loseNext, isNull);
      expect(device.motorOn, isTrue);
      controller.dispose();
    });
  }

  testWidgets('firmware without the timeout gets no keepalive', (tester) async {
    await startMotor(tester, version: '3.0.10');
    await wait(tester, 3);
    expect(device.commands, ['speed']);
    controller.dispose();
  });
}
