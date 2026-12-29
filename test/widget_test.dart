import 'package:dpvcontrol_app/api/dpv_client.dart';
import 'package:dpvcontrol_app/main.dart';
import 'package:dpvcontrol_app/state/device_controller.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('navigation stays usable when automatic WiFi search fails',
      (tester) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    addTearDown(() => debugDefaultTargetPlatformOverride = null);
    SharedPreferences.setMockInitialValues({
      'wifi_ssid': 'DPVControl',
      'wifi_password': 'test-password',
      'wifi_configured': true,
      'wifi_auto_join': true,
    });
    final calls = <String>[];
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        const MethodChannel('dpvcontrol/network'), (call) async {
      calls.add(call.method);
      if (call.method == 'scanWifi') return <String>[];
      return null;
    });
    final controller = DeviceController(
      client: DpvClient(
          httpClient: MockClient((_) async => http.Response('', 503))),
      autoStart: false,
    );
    addTearDown(controller.dispose);
    await tester.pumpWidget(DpvControlApp(controller: controller));
    await controller.start();
    controller.setPaused(true);
    await tester.pump();

    expect(find.textContaining('WLAN DPVControl nicht gefunden'), findsOneWidget);
    expect(calls, isNot(contains('joinWifi')));
    await tester.tap(find.text('Info').last);
    await tester.pump(const Duration(milliseconds: 300));
    expect(tester.widget<NavigationBar>(find.byType(NavigationBar)).selectedIndex,
        5);
    await tester.pump(const Duration(seconds: 1));
  });

  testWidgets('wifi setup dialog renders fields and found networks', (tester) async {
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        const MethodChannel('dpvcontrol/network'), (call) async {
      if (call.method == 'scanWifi') return ['Nachbar', 'DPVControl'];
      return true;
    });
    final controller = DeviceController(
      client: DpvClient(baseUrl: 'http://dpv.test', httpClient: MockClient((_) async => http.Response('', 500))),
      autoStart: false,
    );
    await tester.pumpWidget(DpvControlApp(controller: controller));
    controller.requestWifiSetup('Test-Hinweis');
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pump(const Duration(seconds: 1));

    expect(find.text('WLAN des DPV einrichten'), findsOneWidget);
    expect(find.text('Test-Hinweis'), findsOneWidget);
    expect(find.text('WLAN-Name (SSID)'), findsOneWidget);
    expect(find.text('DPVControl'), findsWidgets);
    expect(find.text('Nachbar'), findsOneWidget);
    expect(find.text('Speichern und verbinden'), findsOneWidget);
    controller.dispose();
  });

  testWidgets('app shows status and navigates to all tabs', (tester) async {
    final client = DpvClient(
      baseUrl: 'http://dpv.test',
      httpClient: MockClient((req) async {
        switch (req.url.path) {
          case '/api/status':
            return http.Response(
                '{"status":"ok","uptime":1000,"batteryLevel":73,"batteryVoltage":50.2,'
                '"motor":false,"lampLevel":0,"beeperEnabled":true}',
                200);
          case '/api/settings':
            return http.Response('{"speedSteps":10,"lampMaxLevels":3,'
                '"lampBrightness":[0,50,200,0,0,0,0,0,0,0]}', 200);
          case '/api/version':
            return http.Response('{"version":"2.0.0"}', 200);
          case '/api/data':
            return http.Response('[]', 200);
          case '/api/sessions':
            return http.Response('[]', 200);
        }
        return http.Response('{"success":false}', 404);
      }),
    );
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        const MethodChannel('dpvcontrol/network'), (_) async => true);
    final controller = DeviceController(client: client, autoStart: false);
    await tester.pumpWidget(DpvControlApp(controller: controller));
    await controller.connect();
    await tester.pump();
    controller.setPaused(true);
    await tester.pump();

    expect(controller.isConnected, isTrue);
    expect(find.text('73%'), findsOneWidget);

    for (final label in ['Remote', 'Daten', 'Sessions', 'Setup', 'Info']) {
      await tester.tap(find.text(label).last);
      await tester.pump(const Duration(milliseconds: 300));
    }
    expect(controller.version?.version, '2.0.0');
    expect(find.text('Gerät-WLAN'), findsOneWidget);
    controller.dispose();
  });
}
