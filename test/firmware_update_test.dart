import 'dart:async';
import 'dart:convert';

import 'package:dpvcontrol_app/api/dpv_client.dart';
import 'package:dpvcontrol_app/api/firmware_update_service.dart';
import 'package:dpvcontrol_app/state/device_controller.dart';
import 'package:dpvcontrol_app/widgets/firmware_update_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:provider/provider.dart';

const releaseUrl =
    'https://github.com/BubTec/DPVControl/releases/download/v3.0.10/firmware.bin';

Map<String, Object> release({
  String url = releaseUrl,
  bool prerelease = false,
  String name = 'firmware.bin',
}) => {
  'tag_name': 'v3.0.10',
  'draft': false,
  'prerelease': prerelease,
  'assets': [
    {'name': name, 'state': 'uploaded', 'browser_download_url': url},
  ],
};

void main() {
  test('only newer stable official firmware updates are offered', () {
    final findUpdate = FirmwareUpdateService.newerReleaseTag;
    expect(findUpdate(release(), '3.0.9'), 'v3.0.10');
    expect(findUpdate(release(), '3.0.10'), isNull);
    expect(findUpdate(release(), '3.1.0'), isNull);
    expect(findUpdate(release(prerelease: true), '3.0.9'), isNull);
    expect(findUpdate(release(name: 'bootloader.bin'), '3.0.9'), isNull);
    expect(
      findUpdate(release(url: 'https://other.invalid/firmware.bin'), '3.0.9'),
      isNull,
    );
    expect(FirmwareUpdateService.supportsAutomaticUpdate('3.0.7'), isFalse);
    expect(FirmwareUpdateService.supportsAutomaticUpdate('3.0.8'), isTrue);
    expect(FirmwareUpdateService.supportsAutomaticUpdate('unknown'), isFalse);
  });

  test(
    'the queued firmware update never goes to a different controller',
    () async {
      final started = Completer<void>();
      final reply = Completer<http.Response>();
      final paths = <String>[];
      final client = DpvClient(
        httpClient: MockClient((request) {
          paths.add(request.url.path);
          started.complete();
          return reply.future;
        }),
      );
      addTearDown(client.close);
      final status = client.getStatus();
      await started.future;
      final update = client.updateFirmware(
        releaseUrl,
        expectedBaseUrl: client.baseUrl,
      );
      final checked = expectLater(update, throwsA(isA<DpvApiException>()));
      client.baseUrl = 'http://192.168.1.2';
      reply.complete(http.Response('{"status":"ok"}', 200));
      await status;
      await checked;
      expect(paths, ['/api/status']);
    },
  );

  test('a lost update reply makes the app read the version again', () async {
    var version = '3.0.9';
    final client = DpvClient(
      httpClient: MockClient((request) async {
        switch (request.url.path) {
          case '/api/status':
            return http.Response('{"status":"ok","motor":false}', 200);
          case '/api/version':
            return http.Response('{"version":"$version"}', 200);
          case '/api/settings':
            return http.Response('{}', 200);
          case '/api/data':
            return http.Response('[]', 200);
          case '/api/firmware/update':
            // The controller restarts before its reply arrives.
            version = '3.0.10';
            throw http.ClientException('Connection reset by peer');
        }
        throw StateError('Unexpected request ${request.url.path}');
      }),
    );
    final device = DeviceController(client: client, autoStart: false);
    addTearDown(device.dispose);
    await device.connect();
    device.setPaused(true);
    await pumpEventQueue();
    expect(device.version?.version, '3.0.9');

    await expectLater(
      device.updateFirmware(
        releaseUrl,
        expectedBaseUrl: client.baseUrl,
        expectedVersion: '3.0.9',
      ),
      throwsA(isA<DpvApiException>()),
    );
    expect(device.version, isNull);
    expect(device.isConnected, isFalse);

    await device.connect();
    await pumpEventQueue();
    expect(device.version?.version, '3.0.10');
  });

  testWidgets(
    'firmware update posts only after confirmation and offers manual fallback on 404',
    (tester) async {
      const channel = MethodChannel('dpvcontrol/app_update');
      const network = MethodChannel('dpvcontrol/network');
      final messenger = tester.binding.defaultBinaryMessenger;
      final calls = <MethodCall>[];
      messenger.setMockMethodCallHandler(channel, (call) async {
        calls.add(call);
        return call.method == 'latestRelease' ? jsonEncode(release()) : true;
      });
      messenger.setMockMethodCallHandler(network, (_) async => true);
      addTearDown(() => messenger.setMockMethodCallHandler(channel, null));
      addTearDown(() => messenger.setMockMethodCallHandler(network, null));
      final updates = <http.Request>[];
      final client = DpvClient(
        httpClient: MockClient((request) async {
          switch (request.url.path) {
            case '/api/status':
              return http.Response('{"status":"ok","motor":false}', 200);
            case '/api/version':
              return http.Response('{"version":"3.0.9"}', 200);
            case '/api/settings':
              return http.Response('{}', 200);
            case '/api/data':
              return http.Response('[]', 200);
            case '/api/firmware/update':
              updates.add(request);
              return http.Response(
                '{"success":false,"error":"Not found"}',
                404,
              );
          }
          throw StateError('Unexpected request ${request.url.path}');
        }),
      );
      final device = DeviceController(client: client, autoStart: false);
      addTearDown(device.dispose);
      await device.connect();
      device.setPaused(true);
      await tester.pumpWidget(
        ChangeNotifierProvider.value(
          value: device,
          child: const MaterialApp(home: Scaffold(body: FirmwareUpdateCard())),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Nach Firmware suchen'));
      await tester.pumpAndSettle();
      expect(calls.single.arguments, {'repository': 'BubTec/DPVControl'});
      await tester.tap(find.text('Firmware v3.0.10 installieren'));
      await tester.pumpAndSettle();
      expect(updates, isEmpty);
      await tester.tap(find.text('Abbrechen'));
      await tester.pumpAndSettle();
      expect(updates, isEmpty);

      await tester.tap(find.text('Firmware v3.0.10 installieren'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Installieren'));
      await tester.pumpAndSettle();
      expect(updates.single.method, 'POST');
      expect(jsonDecode(updates.single.body), {'url': releaseUrl});
      expect(
        find.textContaining('unterstützt kein automatisches Update'),
        findsOneWidget,
      );
      await tester.tap(find.text('Manuelle Update-Seite öffnen'));
      await tester.pumpAndSettle();
      expect(calls.last.method, 'openFirmwarePage');
      expect(calls.last.arguments, {'url': 'http://4.3.2.1/update'});
    },
  );
}
