import 'package:dpvcontrol_app/api/dpv_client.dart';
import 'package:dpvcontrol_app/l10n/l10n.dart';
import 'package:dpvcontrol_app/main.dart';
import 'package:dpvcontrol_app/state/device_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    appLocale.value = const Locale('de');
  });
  tearDown(() => appLocale.value = const Locale('de'));

  test('device language is used until a language was chosen', () async {
    await loadAppLocale(const Locale('de', 'AT'));
    expect(appLocale.value, const Locale('de'));
    await loadAppLocale(const Locale('fr'));
    expect(appLocale.value, const Locale('en'));

    await setAppLocale(const Locale('de'));
    appLocale.value = const Locale('en');
    await loadAppLocale(const Locale('en'));
    expect(appLocale.value, const Locale('de'));
  });

  test('Android error codes are translated', () {
    final error = PlatformException(code: 'download_http', details: 503);
    expect(
      platformErrorText(l10n, error, 'fallback'),
      'APK-Download fehlgeschlagen (HTTP 503).',
    );
    appLocale.value = const Locale('en');
    expect(
      platformErrorText(l10n, error, 'fallback'),
      'APK download failed (HTTP 503).',
    );
    expect(
      platformErrorText(l10n, PlatformException(code: 'other'), 'fallback'),
      'fallback',
    );
  });

  testWidgets('language can be switched without a device connection', (
    tester,
  ) async {
    final controller = DeviceController(
      client: DpvClient(
        httpClient: MockClient((_) async => http.Response('', 503)),
      ),
      autoStart: false,
    );
    addTearDown(controller.dispose);
    await tester.pumpWidget(DpvControlApp(controller: controller));

    await tester.tap(find.text('Setup'));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Sprache'), findsOneWidget);

    await tester.tap(find.text('English'));
    await tester.pumpAndSettle();
    expect(find.text('Language'), findsOneWidget);
    expect(find.text('Connect to edit device settings.'), findsOneWidget);
    expect(find.text('Data'), findsOneWidget);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString('app_language'), 'en');

    await tester.tap(find.text('Deutsch'));
    await tester.pumpAndSettle();
    expect(find.text('Sprache'), findsOneWidget);
    expect(prefs.getString('app_language'), 'de');
  });

  // Overflow errors fail the test, so this also checks the layout.
  for (final language in ['de', 'en']) {
    testWidgets('all tabs fit on a phone screen ($language)', (tester) async {
      tester.view.physicalSize = const Size(360, 740);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      appLocale.value = Locale(language);
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        const MethodChannel('dpvcontrol/network'),
        (_) async => true,
      );
      final controller = DeviceController(
        client: DpvClient(
          baseUrl: 'http://dpv.test',
          httpClient: MockClient((request) async {
            return switch (request.url.path) {
              '/api/status' => http.Response(
                '{"uptime":1000,"batteryLevel":73,"motor":true,'
                '"waterSensorFront":true,"leakAlarmPersistent":true,'
                '"humidityWarning":true,"loggingActive":false,'
                '"storageTotalBytes":1000,"storageUsedBytes":500}',
                200,
              ),
              '/api/settings' => http.Response(
                '{"speedSteps":10,"minSpeedPercent":0.3,"ledBarBrightness":99,'
                '"humidityWarnPercent":60,"apManualOverride":true,'
                '"logLevel":1,"staSSID":"","lampMaxLevels":3,'
                '"lampBrightness":[0,50,200,0,0,0,0,0,0,0]}',
                200,
              ),
              '/api/version' => http.Response('{"version":"3.0.9"}', 200),
              '/api/sessions' => http.Response(
                '[{"filename":"session_0001-01.bin","sessionNumber":"0001",'
                '"splitInfo":"01","datapoints":1,"startMs":1,"endMs":1}]',
                200,
              ),
              _ => http.Response('[]', 200),
            };
          }),
        ),
        autoStart: false,
      );
      addTearDown(controller.dispose);
      await tester.pumpWidget(DpvControlApp(controller: controller));
      await controller.connect();
      controller.setPaused(true);
      await tester.pumpAndSettle();

      final destinations = find.byType(NavigationDestination);
      for (var tab = 0; tab < 6; tab++) {
        await tester.tap(destinations.at(tab));
        await tester.pumpAndSettle();
        final list = find.byType(ListView).hitTestable();
        for (var i = 0; i < 12 && list.evaluate().isNotEmpty; i++) {
          await tester.drag(list.first, const Offset(0, -500));
          await tester.pumpAndSettle();
        }
        expect(tester.takeException(), isNull);
      }
    });
  }
}
