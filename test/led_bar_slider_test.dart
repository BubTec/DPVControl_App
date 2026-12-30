import 'dart:convert';

import 'package:dpvcontrol_app/api/dpv_client.dart';
import 'package:dpvcontrol_app/main.dart';
import 'package:dpvcontrol_app/state/device_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('the LED bar can be switched off and warns about it', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(800, 4000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues({});
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      const MethodChannel('dpvcontrol/network'),
      (_) async => true,
    );
    Map<String, dynamic>? saved;
    final controller = DeviceController(
      client: DpvClient(
        baseUrl: 'http://dpv.test',
        httpClient: MockClient((request) async {
          if (request.method == 'POST') {
            saved = jsonDecode(request.body) as Map<String, dynamic>;
            return http.Response('{"success":true}', 200);
          }
          return switch (request.url.path) {
            '/api/settings' => http.Response(
              '{"ledBarBrightness":15,"ledBarBrightnessSecond":3}',
              200,
            ),
            '/api/data' || '/api/sessions' => http.Response('[]', 200),
            _ => http.Response('{}', 200),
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
    await tester.tap(find.text('Setup'));
    await tester.pumpAndSettle();

    expect(find.text('Helligkeit: 30 %'), findsOneWidget);
    expect(
      find.text('Bei 0 % sind die optischen Leck- und Feuchtewarnungen aus.'),
      findsOneWidget,
    );
    await tester.drag(find.byType(Slider).first, const Offset(-800, 0));
    await tester.pumpAndSettle();
    expect(find.text('Helligkeit: 0 %'), findsOneWidget);

    await tester.tap(find.text('Auf Gerät speichern'));
    await tester.pumpAndSettle();
    expect(saved, containsPair('ledBarBrightness', 0));
    expect(saved, containsPair('ledBarBrightnessSecond', 3));
  });
}
