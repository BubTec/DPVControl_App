import 'dart:async';

import 'package:dpvcontrol_app/api/dpv_client.dart';
import 'package:dpvcontrol_app/state/device_controller.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
            const MethodChannel('dpvcontrol/network'), (_) async => null);
  });

  test('tries saved home address before the access point', () async {
    SharedPreferences.setMockInitialValues({
      'home_device_url': 'http://192.168.1.42',
    });
    final hosts = <String>[];
    final client = DpvClient(httpClient: MockClient((request) async {
      hosts.add(request.url.host);
      if (request.url.path == '/api/status') return http.Response('{}', 200);
      if (request.url.path == '/api/data') return http.Response('[]', 200);
      return http.Response('{}', 200);
    }));
    final controller = DeviceController(client: client, autoStart: false);
    await controller.start();
    controller.setPaused(true);
    expect(controller.isConnected, isTrue);
    expect(hosts.first, '192.168.1.42');
    controller.dispose();
  });

  test('falls back to AP and remembers reported home IP', () async {
    SharedPreferences.setMockInitialValues({
      'home_device_url': 'http://192.168.1.99',
      'wifi_auto_join': false,
    });
    final hosts = <String>[];
    final client = DpvClient(httpClient: MockClient((request) async {
      hosts.add(request.url.host);
      if (request.url.host == '192.168.1.99') {
        return http.Response('', 503);
      }
      if (request.url.path == '/api/status') {
        return http.Response('{"staIP":"192.168.1.42"}', 200);
      }
      if (request.url.path == '/api/data') return http.Response('[]', 200);
      return http.Response('{}', 200);
    }));
    final controller = DeviceController(client: client, autoStart: false);
    await controller.start();
    controller.setPaused(true);
    expect(controller.isConnected, isTrue);
    expect(hosts.take(2), ['192.168.1.99', '4.3.2.1']);
    expect(controller.homeUrl, 'http://192.168.1.42');
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString('home_device_url'), 'http://192.168.1.42');
    controller.dispose();
  });

  for (final scanResult in [<String>[], null]) {
    test(
        scanResult == null
            ? 'automatic join does not open Android UI when scanning fails'
            : 'automatic join does not open Android UI for an absent network',
        () async {
      debugDefaultTargetPlatformOverride = TargetPlatform.android;
      addTearDown(() => debugDefaultTargetPlatformOverride = null);
      SharedPreferences.setMockInitialValues({
        'wifi_ssid': 'DPVControl',
        'wifi_password': 'test-password',
        'wifi_configured': true,
        'wifi_auto_join': true,
      });
      final calls = <String>[];
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(const MethodChannel('dpvcontrol/network'),
              (call) async {
        calls.add(call.method);
        if (call.method == 'scanWifi') return scanResult;
        if (call.method == 'joinWifi') return false;
        return null;
      });
      final controller = DeviceController(
        client: DpvClient(
          httpClient: MockClient((_) async => http.Response('', 503)),
        ),
        autoStart: false,
      );
      addTearDown(controller.dispose);
      await controller.start();
      controller.setPaused(true);
      expect(calls, contains('scanWifi'));
      expect(calls, isNot(contains('joinWifi')));
      expect(controller.phase, ConnectionPhase.disconnected);
      expect(controller.wifiSetupRequested, isFalse);
      expect(controller.lastError, contains('manuell'));

      await controller.connect();
      controller.setPaused(true);
      expect(calls, contains('joinWifi'));
    });
  }

  test('automatic join still runs when the saved network is visible', () async {
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    addTearDown(() => debugDefaultTargetPlatformOverride = null);
    SharedPreferences.setMockInitialValues({
      'wifi_ssid': 'DPVControl',
      'wifi_password': 'test-password',
      'wifi_configured': true,
      'wifi_auto_join': true,
    });
    final calls = <String>[];
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(const MethodChannel('dpvcontrol/network'),
            (call) async {
      calls.add(call.method);
      if (call.method == 'scanWifi') return ['DPVControl'];
      if (call.method == 'joinWifi') return false;
      return null;
    });
    final controller = DeviceController(
      client: DpvClient(
          httpClient: MockClient((_) async => http.Response('', 503))),
      autoStart: false,
    );
    addTearDown(controller.dispose);
    await controller.start();
    controller.setPaused(true);
    expect(calls, contains('joinWifi'));
  });

  test('a stale WiFi scan cannot override a newer home connection', () async {
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    addTearDown(() => debugDefaultTargetPlatformOverride = null);
    SharedPreferences.setMockInitialValues({
      'wifi_ssid': 'DPVControl',
      'wifi_password': 'test-password',
      'wifi_configured': true,
      'wifi_auto_join': true,
    });
    final scanStarted = Completer<void>();
    final scan = Completer<List<String>>();
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(const MethodChannel('dpvcontrol/network'),
            (call) async {
      if (call.method == 'scanWifi') {
        scanStarted.complete();
        return scan.future;
      }
      return null;
    });
    final controller = DeviceController(
      client: DpvClient(httpClient: MockClient((request) async {
        if (request.url.host != 'home.test') return http.Response('', 503);
        return http.Response(request.url.path == '/api/data' ? '[]' : '{}', 200);
      })),
      autoStart: false,
    );
    addTearDown(controller.dispose);
    final originalAttempt = controller.start();
    await scanStarted.future;
    await controller.setHomeUrl('home.test');
    scan.complete([]);
    await originalAttempt;
    controller.setPaused(true);
    expect(controller.isConnected, isTrue);
    expect(controller.baseUrl, 'http://home.test');
  });
}
